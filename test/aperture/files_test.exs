defmodule Aperture.FilesTest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  alias Aperture.{AgentFixtures, Chat, FakeAgent, FakeCodex, Launcher, NodeClient, Store, Tmux}
  alias Aperture.Chat.Uploads
  @endpoint Aperture.Web.Endpoint
  @png <<137, 80, 78, 71, 13, 10, 26, 10, 42>>
  @pdf "%PDF-1.7\n%%EOF\n"
  @zip <<"PK", 5, 6, 0::144>>
  @mib 1024 * 1024

  setup_all do
    on_exit(fn -> Tmux.kill_session(Application.fetch_env!(:aperture, :tmux_session)) end)
  end

  defp launch(harness) do
    name = AgentFixtures.define(AgentFixtures.unique("file"), %{"harness" => harness})
    on_exit(fn -> Launcher.stop_agent(name) end)
    run = Application.fetch_env!(:aperture, :run_dir)

    {args, fake} =
      case harness do
        "claude" ->
          assert {:ok, :started} = Launcher.start_agent(name)
          config = Path.join(run, name <> ".mcp.json") |> File.read!() |> JSON.decode!()
          {config["mcpServers"]["aperture"]["args"], nil}

        "codex" ->
          launch = Task.async(fn -> Launcher.start_agent(name) end)
          log = Application.fetch_env!(:aperture, :launch_env)["FAKE_LOG_DIR"]
          argv = Path.join(log, "codex-app-server-#{name}.args")
          FakeAgent.wait_until(fn -> File.exists?(argv) end, "no app-server args")
          fake = FakeCodex.start(Path.join(run, name <> ".sock"))
          assert {:ok, :started} = Task.await(launch, 10_000)
          raw = File.read!(argv) |> String.split(<<0>>)

          "mcp_servers.aperture.args=" <> args =
            Enum.find(raw, &String.starts_with?(&1, "mcp_servers.aperture.args="))

          {JSON.decode!(args), fake}
      end

    assert [_, outbox | _] = Enum.drop_while(args, &(&1 != "--outbox"))
    assert File.dir?(outbox)
    assert File.read!(Path.join(run, name <> ".prompt.md")) =~ outbox
    mcp = NodeClient.start("aperture-mcp.mjs", tl(args))
    on_exit(fn -> NodeClient.kill(mcp) end)
    {name, outbox, mcp, fake}
  end

  defp send_files(client, files, extras \\ %{}) do
    id = System.unique_integer([:positive])
    args = Map.merge(%{to: "operator", body: "", files: files}, extras)
    params = %{name: "send_message", arguments: args}

    NodeClient.write(
      client,
      JSON.encode!(%{jsonrpc: "2.0", id: id, method: "tools/call", params: params}) <> "\n"
    )

    line = NodeClient.wait_line(client, &String.contains?(&1, ~s("id":#{id})), 30_000)
    JSON.decode!(line)["result"]
  end

  for harness <- ["claude", "codex"] do
    test "#{harness}: launcher → real shim → stored chat and LiveView → agent" do
      {name, dir, client, fake} = launch(unquote(harness))
      {:ok, view, _} = live(build_conn(), "/?chat=#{name}")

      files = [
        {"plan.md", "# Release\n"},
        {"guide.pdf", @pdf},
        {"batch.zip", @zip},
        {"map.png", @png}
      ]

      for {file, data} <- files, do: File.write!(Path.join(dir, file), data)
      result = send_files(client, Enum.map(files, &elem(&1, 0)), %{from: "not-the-launcher"})
      refute result["isError"]
      assert [%{id: id, body: "", attachments: attachments}] = Chat.history(name)
      assert hd(result["content"])["text"] =~ "##{id}"
      assert Enum.map(attachments, & &1.name) == Enum.map(files, &elem(&1, 0))

      for att <- attachments do
        assert has_element?(view, "a[href='/downloads/#{att.id}']", "Download")
        assert render(view) =~ att.name
        refute render(view) =~ att.path
      end

      assert has_element?(view, ".shot img")
      {:ok, reloaded, _} = live(build_conn(), "/?chat=#{name}")
      assert has_element?(reloaded, "#messages-#{id}", "guide.pdf")

      upload =
        file_input(view, "#chat-form", :images, [
          %{name: "readme.md", content: "# Manual", type: "text/markdown"},
          %{name: "example.png", content: @png, type: "image/png"}
        ])

      assert render_upload(upload, "readme.md") =~ "readme.md"
      render_upload(upload, "example.png")
      view |> form("#chat-form", body: "") |> render_submit()
      assert [_, %{id: sent, body: "", attachments: received}] = Chat.history(name)
      doc = Enum.find(received, &(&1.name == "readme.md"))
      image = Enum.find(received, &(&1.name == "example.png"))
      assert File.read!(doc.path) == "# Manual"
      assert Store.get(sent).body =~ "[file attached: #{doc.path}]"

      if fake do
        FakeAgent.wait_until(fn -> FakeCodex.injects(fake) != [] end, "no Codex turn")
        {_, text, params} = List.last(FakeCodex.injects(fake))
        assert text =~ doc.path

        assert Enum.filter(params["input"], &(&1["type"] == "localImage")) == [
                 %{"type" => "localImage", "path" => image.path}
               ]
      else
        FakeAgent.wait_until(fn -> Store.get(sent).acked_at != nil end, "no Claude ack")
      end
    end
  end

  test "Word, Excel, CSV and plain text round trip through MCP and LiveView as downloads only" do
    {name, dir, client, _} = launch("claude")
    {:ok, view, _} = live(build_conn(), "/?chat=#{name}")

    files = [
      %{name: "list.txt", content: String.duplicate("a", 65_535) <> "é", type: "text/plain"},
      %{name: "receitas.csv", content: "café,10\n", type: "text/csv"},
      %{
        name: "plan.docx",
        content: @zip,
        type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      },
      %{
        name: "data.xlsx",
        content: @zip,
        type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      }
    ]

    for file <- files, do: File.write!(Path.join(dir, file.name), file.content)
    refute send_files(client, Enum.map(files, & &1.name))["isError"]
    upload = file_input(view, "#chat-form", :images, files)
    for file <- files, do: render_upload(upload, file.name)
    view |> form("#chat-form", body: "") |> render_submit()
    assert [%{dir: :in}, %{dir: :out}] = messages = Chat.history(name)
    refute has_element?(view, ".shot")

    for message <- messages, file <- files do
      att = Enum.find(message.attachments, &(&1.name == file.name))
      assert att.mime == file.type
      assert att.url == "/downloads/" <> att.id
      assert has_element?(view, "a[href='#{att.url}']", "Download")
      conn = Plug.Test.conn(:get, att.url)
      assert Aperture.Web.Upload.serve(conn, att.id, :image).status == 404
      download = Aperture.Web.Upload.serve(conn, att.id, :download)
      assert ["attachment;" <> _] = Plug.Conn.get_resp_header(download, "content-disposition")
      assert download.resp_body == file.content
    end
  end

  test "MCP rejects unsafe files, stale sender and mixed invalid batches without partial delivery" do
    {name, dir, client, _} = launch("claude")
    File.write!(Path.join(dir, "ok.md"), "# Hi")
    File.write!(Path.join(dir, "bad.pdf"), @png)
    File.write!(Path.join(dir, "bad.md"), <<255>>)
    File.write!(Path.join(dir, "bad.txt"), "null\0byte")
    File.write!(Path.join(dir, "bad.csv"), <<255>>)
    File.write!(Path.join(dir, "bad.xlsx"), @pdf)
    File.write!(Path.join(dir, "bad.docx"), "not zipped")
    File.ln_s!("ok.md", Path.join(dir, "link.md"))

    File.open!(Path.join(dir, "huge.pdf"), [:write, :binary], fn io ->
      :ok = IO.binwrite(io, @pdf)
      :ok = :file.pwrite(io, 50 * @mib, "x")
    end)

    before = Path.wildcard(Path.join(Uploads.dir(), "*"))

    for files <- [
          ["ok.md", "bad.pdf"],
          ["bad.md"],
          ["bad.csv"],
          ["bad.txt"],
          ["bad.docx"],
          ["bad.xlsx"],
          ["huge.pdf"],
          ["link.md"],
          ["../ok.md"],
          ["/ok.md"],
          List.duplicate("ok.md", 7)
        ] do
      assert send_files(client, files)["isError"], inspect(files)
    end

    assert send_files(client, ["ok.md"], %{to: "another"})["isError"]
    Launcher.stop_agent(name)
    assert send_files(client, ["ok.md"])["isError"]
    assert [] == Chat.history(name)
    assert before == Path.wildcard(Path.join(Uploads.dir(), "*"))
  end

  test "the multipart receiver rejects both extra and missing bytes without trusting the shim" do
    {name, _, _, _} = launch("claude")

    for size <- [1, 3] do
      manifest = JSON.encode!(%{body: "not delivered", files: [%{name: "a.md", size: size}]})

      body =
        "--demo\r\nContent-Disposition: form-data; name=manifest\r\n\r\n" <>
          manifest <>
          "\r\n--demo\r\nContent-Disposition: form-data; name=file\r\n\r\nOK\r\n--demo--\r\n"

      conn =
        Plug.Test.conn(:post, "/messages/files", body)
        |> Plug.Conn.put_req_header("content-type", "multipart/form-data; boundary=demo")
        |> Plug.Conn.put_req_header("x-aperture-agent", name)
        |> Plug.Conn.put_req_header("x-aperture-run", Launcher.lifecycle(name).run_id)

      assert {_, {:error, :storage}} = Aperture.Hub.FileMessage.receive_files(conn)
    end

    assert [] == Chat.history(name)
  end

  test "the configured reserve blocks both ingress paths, leaving text chat usable" do
    {name, dir, client, _} = launch("claude")
    File.write!(Path.join(dir, "ok.md"), "# Hi")
    Application.put_env(:aperture, :upload_reserve_gib, 1_000_000)
    on_exit(fn -> Application.delete_env(:aperture, :upload_reserve_gib) end)
    assert {:error, :no_space} = Uploads.store_file(Path.join(dir, "ok.md"), "ok.md")
    result = send_files(client, ["ok.md"])
    assert result["isError"]
    assert hd(result["content"])["text"] =~ "GiB free"
    assert [] == Chat.history(name)
    assert {:ok, _} = Chat.send(name, "still here")
  end

  test "storage check fails closed when the upload directory is unavailable" do
    previous = Uploads.dir()
    on_exit(fn -> Application.put_env(:aperture, :uploads_dir, previous) end)
    Application.put_env(:aperture, :uploads_dir, Application.fetch_env!(:aperture, :db_path))
    assert {:error, :no_space} = Uploads.preflight([{"a.pdf", 10}])
    assert Uploads.error_text(:no_space) =~ "5 GiB"
  end

  test "an existing image-only database migrates in place and reopens" do
    alias Exqlite.Sqlite3
    {:ok, path} = Uploads.temp_file()
    {:ok, db} = Sqlite3.open(path)

    :ok =
      Sqlite3.execute(db, """
        CREATE TABLE messages (id INTEGER PRIMARY KEY, from_agent TEXT, to_agent TEXT,
                               body TEXT, inserted_at TEXT, acked_at TEXT);
        CREATE TABLE message_attachments (message_id INTEGER, position INTEGER,
                               upload_id TEXT, path TEXT, mime TEXT, size INTEGER);
        INSERT INTO messages VALUES (1,'operator','agent','','2026-01-01',NULL);
        INSERT INTO message_attachments VALUES (1,0,'old.png','/old.png','image/png',44);
      """)

    :ok = Sqlite3.close(db)

    for _ <- 1..2 do
      {:ok, pid} = GenServer.start_link(Store, path: path)
      assert ["old.png", 44] = GenServer.call(pid, {:operator_attachment, "old.png"})
      assert %{attachments: [%{id: "old.png"}]} = GenServer.call(pid, {:get, 1})
      GenServer.stop(pid)
    end
  end

  test "team members cannot deliver files even with an active launch receipt" do
    root = Application.fetch_env!(:aperture, :run_dir)
    teams = Application.fetch_env!(:aperture, :teams_path)
    previous = File.read(teams)

    on_exit(fn ->
      case previous do
        {:ok, data} -> File.write!(teams, data)
        _ -> File.rm(teams)
      end
    end)

    member = AgentFixtures.unique("team-dev")

    File.write!(
      teams,
      JSON.encode!(%{
        "demo" => %{
          "name" => "demo",
          "members" => [
            %{"name" => member, "role" => "dev", "brief" => "test", "harness" => "claude"}
          ]
        }
      })
    )

    Aperture.Launcher.Run.prepare(root, member)
    Aperture.Launcher.Run.state(root, member, :started)
    File.write!(Path.join(root, "demo.md"), "demo")

    client =
      NodeClient.start("aperture-mcp.mjs", [
        "--agent",
        member,
        "--hub",
        "http://127.0.0.1:#{Application.fetch_env!(:aperture, :port)}",
        "--outbox",
        root,
        "--run-file",
        Path.join(root, member <> ".run")
      ])

    on_exit(fn -> NodeClient.kill(client) end)
    assert send_files(client, ["demo.md"])["isError"]
    assert [] == Chat.history(member)
  end

  test "file, image, count and total limits include their exact boundaries" do
    for {name, limit} <- [{"a.zip", 50}, {"b.pdf", 50}, {"c.md", 50}, {"d.png", 10}] do
      assert :ok = Uploads.validate_batch([{name, limit * @mib}])
      assert {:error, :too_large} = Uploads.validate_batch([{name, limit * @mib + 1}])
    end

    assert :ok = Uploads.validate_batch(List.duplicate({"a.pdf", 25 * @mib}, 6))
    assert :ok = Uploads.validate_batch(List.duplicate({"a.zip", 50 * @mib}, 3))

    assert {:error, :batch_too_large} =
             Uploads.validate_batch([{"x.md", 1} | List.duplicate({"a.zip", 50 * @mib}, 3)])

    assert {:error, :too_many_files} = Uploads.validate_batch(List.duplicate({"x.md", 1}, 7))
  end
end
