defmodule Aperture.Web.RemoteTest do
  use ExUnit.Case, async: false

  # Act as Serve on the loopback hop. No external DNS, TLS or real identities.
  @host {"host", "mini.example.ts.net"}
  @login {"tailscale-user-login", "operator@example.test"}
  @origin {"origin", "https://mini.example.ts.net"}
  @headers [@host, @login]
  @ws [@origin | @headers]

  setup_all do
    children = Supervisor.which_children(Aperture.Supervisor)
    assert {:remote_ui, pid, _, _} = List.keyfind(children, :remote_ui, 0)
    assert {:ok, {{127, 0, 0, 1}, port}} = ThousandIsland.listener_info(pid)
    assert port != Application.fetch_env!(:aperture, :port)
    %{port: port}
  end

  test "the deployment config is opt-in and fails closed on partial or malformed settings" do
    host = "APERTURE_SERVE_HOST"
    login = "APERTURE_SERVE_LOGIN"
    previous = Map.take(System.get_env(), [host, login])

    on_exit(fn ->
      Enum.each([host, login], &System.delete_env/1)
      System.put_env(previous)
    end)

    read = fn -> Config.Reader.read!("config/runtime.exs", env: :dev)[:aperture] end
    Enum.each([host, login], &System.delete_env/1)
    off = read.()
    refute off[:remote_ui]
    assert off[Aperture.Web.Endpoint][:check_origin] == ["//127.0.0.1", "//localhost"]

    System.put_env(host, elem(@host, 1))
    assert_raise RuntimeError, ~r/set both/, read
    System.put_env(login, elem(@login, 1))
    enabled = read.()
    assert enabled[:remote_ui][:port] == 4519

    assert enabled[Aperture.Web.Endpoint][:check_origin] ==
             ["//127.0.0.1", "//localhost", elem(@origin, 1)]

    System.put_env(host, "*.example.ts.net")
    assert_raise RuntimeError, ~r/set both/, read
  end

  test "named files require the same gate and never render inline", %{port: port} do
    data = "# Plan\n<script>ignored</script>"
    {:ok, path} = Aperture.Chat.Uploads.temp_file()
    File.write!(path, data)
    {:ok, file} = Aperture.Chat.Uploads.store_file(path, "plano final.md")
    assert {:ok, _, _} = Aperture.Chat.deliver_staged("docs", "operator", "", [{:ok, file}])
    Aperture.Chat.mark_read("docs")
    assert {404, _, _} = request(port, "/uploads/" <> file.id)
    assert {403, _, _} = request(port, file.url, [@host, {"tailscale-user-login", "other"}])
    assert {200, headers, ^data} = request(port, file.url)
    assert {"content-disposition", disposition} = List.keyfind(headers, "content-disposition", 0)
    assert disposition =~ "filename*=UTF-8''plano%20final.md"
    assert {"x-content-type-options", "nosniff"} in headers
  end

  test "only the page, PWA, health and attachment routes are exposed", %{port: port} do
    for path <- ~w(/ /assets/app.css /assets/app.js /assets/vendor/phoenix.min.js
                    /assets/vendor/phoenix_live_view.min.js /icons/icon-192.png
                    /manifest.webmanifest /sw.js /offline.html /health) do
      assert {200, _, _} = request(port, path)
      assert {403, _, _} = request(port, path, [@host])
    end

    png = <<137, 80, 78, 71, 13, 10, 26, 10, 42>>
    {:ok, upload} = Aperture.Chat.store_upload_binary(png)
    assert {404, _, _} = request(port, upload.url)
    assert {404, _, _} = request(port, "/downloads/" <> upload.id)
    {:ok, _} = Aperture.Chat.send("remote", "", [upload.id])
    download = "/downloads/" <> upload.id
    assert {403, _, _} = request(port, download, [@host])
    assert {403, _, _} = request(port, download, [@host, {"tailscale-user-login", "other"}])
    assert {200, file_headers, bytes} = request(port, download)
    assert :crypto.hash(:sha256, bytes) == :crypto.hash(:sha256, png)
    assert {"cache-control", "private, no-store"} in file_headers

    assert {"content-disposition", "attachment;" <> _} =
             List.keyfind(file_headers, "content-disposition", 0)

    assert {404, _, _} = request(port, "/downloads/..%2Fsecret")
    assert {404, _, _} = request(port, "/messages/files", @ws, :post)
    assert {403, _, _} = request(port, upload.url, [@host])
    assert {200, headers, ^png} = request(port, upload.url, @ws)
    assert {"x-content-type-options", "nosniff"} in headers
    assert {"cache-control", "private, no-store"} in headers
    assert {404, _, _} = request(port, "/uploads/..%2Fsecret.png")

    for path <- ~w(/agents /inbox /messages /teams /presence /recall /ui/state /ui/events
                    /beads/list /codex/bridges /live/longpoll /unknown) do
      assert {404, _, _} = request(port, path)
    end

    for path <- ~w(/ /health /messages /beads/list /operator/ack /agents/glados/restart) do
      assert {404, _, _} = request(port, path, @ws, :post)
    end

    assert {404, _, _} = request(port, "/inbox", @ws, :ws)
  end

  test "exact Host, single identity and strict Origin on HTTP and actual upgrades", %{port: port} do
    for headers <- [
          [@host],
          [@host, {"tailscale-user-login", "someone@example.test"}],
          [@host, {"x-forwarded-user", elem(@login, 1)}],
          [@host, @login, @login],
          [@host, {"tailscale-user-login", "operator@example.test,other"}],
          [@host, @login, {"tailscale-user-login", "other"}],
          [{"host", "localhost"}, @login],
          [{"host", "mini.example.ts.net:444"}, @login],
          [{"host", "wrong.example"}, {"x-forwarded-host", elem(@host, 1)}, @login]
        ] do
      assert {403, _, _} = request(port, "/", headers)
      assert {403, _, _} = request(port, "/live/websocket", [@origin | headers], :ws)
    end

    for origins <- [
          [@origin, @origin],
          [{"origin", "null"}],
          [{"origin", "https://foreign.test"}],
          [{"origin", "http://mini.example.ts.net"}],
          [{"origin", "https://mini.example.ts.net:444"}]
        ] do
      assert {403, _, _} = request(port, "/", origins ++ @headers)
      assert {403, _, _} = request(port, "/live/websocket", origins ++ @headers, :ws)
    end

    assert {403, _, _} = request(port, "/live/websocket", @headers, :ws)
  end

  test "the original listener stays local even with Serve headers" do
    port = Application.fetch_env!(:aperture, :port)
    assert {200, _, _} = request(port, "/agents", [])
    assert {403, _, _} = request(port, "/agents", @headers)
    assert {403, _, _} = request(port, "/live/websocket", [@origin], :ws)
  end

  test "secure cookie and CSRF token allow a real LiveView join, not just a 101", %{port: port} do
    assert {200, headers, html} = request(port, "/")
    {"set-cookie", cookie} = List.keyfind(headers, "set-cookie", 0)
    assert String.downcase(cookie) =~ "; secure"
    session = {"cookie", hd(String.split(cookie, ";"))}
    doc = LazyHTML.from_document(html)
    [csrf] = doc |> LazyHTML.query(~s(meta[name="csrf-token"])) |> LazyHTML.attribute("content")
    root = LazyHTML.query(doc, "[data-phx-main]")
    [id] = LazyHTML.attribute(root, "id")

    payload = %{
      "url" => elem(@origin, 1) <> "/",
      "params" => %{},
      "session" => hd(LazyHTML.attribute(root, "data-phx-session")),
      "static" => hd(LazyHTML.attribute(root, "data-phx-static"))
    }

    for {token, expected} <- [{csrf, "ok"}, {"wrong", "error"}] do
      path = "/live/websocket?vsn=2.0.0&_csrf_token=" <> URI.encode_www_form(token)
      assert {101, _, ws} = request(port, path, [session | @ws], :ws)
      topic = "lv:" <> id
      join = JSON.encode!(["1", "1", topic, "phx_join", payload])
      {:ok, ws} = Aperture.WS.send_text(ws, join)
      assert ["1", "1", ^topic, "phx_reply", %{"status" => ^expected}] = reply(ws)
      Mint.HTTP.close(ws.conn)
    end
  end

  defp reply(ws) do
    receive do
      message ->
        case Aperture.WS.handle_message(ws, message) do
          {:ok, _, [text | _]} -> JSON.decode!(text)
          {:ok, ws, []} -> reply(ws)
          :unknown -> reply(ws)
        end
    after
      5_000 -> flunk("no LiveView reply")
    end
  end

  defp request(port, path, headers \\ @headers, method \\ :get) do
    {:ok, conn} = Mint.HTTP.connect(:http, "127.0.0.1", port, mode: :passive)

    {:ok, conn, ref} =
      case method do
        :ws -> Mint.WebSocket.upgrade(:ws, conn, path, headers)
        :post -> Mint.HTTP.request(conn, "POST", path, headers, "{}")
        :get -> Mint.HTTP.request(conn, "GET", path, headers, nil)
      end

    {conn, status, headers, body} = recv(conn, ref, [])

    if status == 101 do
      {:ok, conn, socket} = Mint.WebSocket.new(conn, ref, status, headers)
      {:ok, conn} = Mint.HTTP.set_mode(conn, :active)
      {101, headers, %Aperture.WS{conn: conn, ref: ref, websocket: socket}}
    else
      Mint.HTTP.close(conn)
      {status, headers, body}
    end
  end

  defp recv(conn, ref, acc) do
    {:ok, conn, events} = Mint.HTTP.recv(conn, 0, 5000)

    if {:done, ref} in events do
      [{:status, ^ref, status}, {:headers, ^ref, headers} | rest] = acc ++ events
      body = for {:data, ^ref, data} <- rest, into: "", do: data
      {conn, status, headers, body}
    else
      recv(conn, ref, acc ++ events)
    end
  end
end
