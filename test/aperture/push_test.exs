defmodule Aperture.PushTest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  alias Aperture.{Chat, Push, Router, Store}
  alias Aperture.Push.{Sender, Worker}
  @endpoint Aperture.Web.Endpoint

  setup do
    path = Path.join(Application.fetch_env!(:aperture, :run_dir), "push-test/vapid")
    assert :ok = Push.configure("https://example.test/contact", path)

    on_exit(fn ->
      for id <- ~w(phone laptop) do
        Push.disable(endpoint(id))
      end

      Application.delete_env(:web_push, :vapid)
      Chat.mark_read("atlas")
    end)

    %{path: path}
  end

  defp endpoint(id), do: "https://web.push.apple.com/" <> id

  defp sub(id) do
    %{
      "endpoint" => endpoint(id),
      "keys" => %{
        "p256dh" => WebPush.Vapid.generate_keypair().public_key,
        "auth" => Base.url_encode64(:crypto.strong_rand_bytes(16), padding: false)
      }
    }
  end

  test "opt-in contact, persistent private keys, no subscription secrets in Phoenix log parameters",
       %{path: path} do
    assert Bitwise.band(File.stat!(path).mode, 0o777) == 0o600
    key = Push.public_key()
    assert is_binary(key)
    Application.delete_env(:web_push, :vapid)

    for subject <- [nil, "", "http://insecure.test", "mailto:", "https://user@example.test"] do
      refute Push.configure(subject, path) == :ok
      assert is_nil(Push.public_key())
    end

    assert :ok = Push.configure("mailto:push@example.test", path)
    assert Push.public_key() == key

    assert %{"subscription" => "[FILTERED]"} =
             Phoenix.Logger.filter_values(%{"subscription" => sub("phone")})
  end

  test "authenticated LiveView enables or removes one device, never accepts arbitrary destinations" do
    {:ok, view, _} = live(build_conn(), "/")
    assert has_element?(view, "#notifier[data-key]", "Enable notifications")
    phone = sub("phone")

    for url <- [
          "http://web.push.apple.com/id",
          "https://127.0.0.1/x",
          "https://web.push.apple.com.example.test/a",
          "https://web.push.apple.com@host.test/a",
          "https://web.push.apple.com:8443/id",
          "https://fcm.googleapis.com/other",
          "https://web.push.apple.com/a#fragment",
          "https://web.push.apple.com/../id"
        ] do
      render_hook(view, "push_enable", %{subscription: %{phone | "endpoint" => url}})
      assert_reply(view, %{ok: false})
    end

    assert :error = Push.enable(put_in(phone, ["keys", "p256dh"], "invalid"))

    for device <- [phone, phone, sub("laptop")] do
      render_hook(view, "push_enable", %{subscription: device})
      assert_reply(view, %{ok: true})
    end

    render_hook(view, "push_disable", %{endpoint: endpoint("phone")})
    assert_reply(view, %{ok: true})
    assert {:ok, id, _} = Router.send_message("atlas", "operator", "not in payload")
    now = System.system_time(:second) + 4
    assert %{endpoint: url, id: ^id} = job = Store.push({:next, now})
    assert url == endpoint("laptop")
    assert Sender.payload(job) == %{id: id, agent: "atlas"}
    assert :ok = Store.push({:finish, job, :ok, now})
    assert :idle == Store.push({:next, now})
  end

  test "private database and pending work survive a Store reopen" do
    path = Path.join(Application.fetch_env!(:aperture, :run_dir), "push-test/private.db")
    {:ok, first} = GenServer.start_link(Store, path: path)
    {:ok, device} = WebPush.Subscription.from_map(sub("phone"))
    :ok = GenServer.call(first, {:push, {:enable, device}})
    {:ok, %{id: id}} = GenServer.call(first, {:insert, "atlas", "operator", "private", []})

    for file <- [path, path <> "-wal", path <> "-shm"] do
      assert Bitwise.band(File.stat!(file).mode, 0o777) == 0o600
    end

    GenServer.stop(first)
    {:ok, second} = GenServer.start_link(Store, path: path)
    assert %{id: ^id} = GenServer.call(second, {:push, {:next, System.system_time(:second) + 5}})
    GenServer.stop(second)
  end

  test "a malformed or exposed key is not used or silently rotated", %{path: path} do
    unsafe = path <> ".unsafe"
    File.write!(unsafe, "{}")
    File.chmod!(unsafe, 0o644)
    Application.delete_env(:web_push, :vapid)
    assert :error = Push.configure("https://example.test", unsafe)
    assert :error = Push.enable(sub("phone"))
    File.chmod!(unsafe, 0o600)
    assert :error = Push.configure("https://example.test", unsafe)
    assert File.read!(unsafe) == "{}"
  end

  test "retry expires, read and archived messages are skipped, stale devices are dropped" do
    assert :ok = Push.enable(sub("phone"))
    {:ok, _, _} = Router.send_message("operator", "atlas", "outgoing")
    {:ok, _, _} = Router.send_message("atlas", "operator", "read")
    Chat.mark_read("atlas")
    now = System.system_time(:second) + 4
    assert :idle == Store.push({:next, now})
    {:ok, _, _} = Router.send_message("atlas", "operator", "reset")
    :ok = Chat.reset("atlas")
    assert :idle == Store.push({:next, now})
    {:ok, id, _} = Router.send_message("atlas", "operator", "retry")
    assert %{id: ^id} = job = Store.push({:next, now})
    :ok = Store.push({:finish, job, :retry, now})
    assert {:wait, _} = Store.push({:next, now})
    assert %{id: ^id} = Store.push({:next, now + 60})
    assert %{id: ^id} = Store.push({:next, now + 3600})
    assert :idle == Store.push({:next, job.expires})
    {:ok, _, _} = Router.send_message("atlas", "operator", "expired device")
    job = Store.push({:next, now})
    :ok = Store.push({:finish, job, :gone, now})
    {:ok, _, _} = Router.send_message("atlas", "operator", "no recipients")
    assert :idle == Store.push({:next, now})
  end

  # Real Finch → Bandit. Only the test transport maps a validated request
  # onto this local socket, after encryption and signing.
  defp provider do
    owner = self()

    plug = fn conn, _ ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      headers = Map.new(conn.req_headers)
      signed = String.starts_with?(headers["authorization"], "vapid t=")

      encrypted =
        headers["content-encoding"] == "aes128gcm" and
          byte_size(body) > 100 and not String.contains?(body, "private message")

      send(owner, {:ttl, String.to_integer(headers["ttl"])})
      send(owner, {:post, self(), headers["topic"], signed, encrypted})

      receive do
        {:reply, status} ->
          conn
          |> Plug.Conn.put_resp_header("location", "/no-redirect")
          |> Plug.Conn.send_resp(status, "")
      after
        5000 -> Plug.Conn.send_resp(conn, 503, "")
      end
    end

    pid = start_supervised!({Bandit, plug: plug, ip: {127, 0, 0, 1}, port: 0, startup_log: false})
    {:ok, {_, port}} = ThousandIsland.listener_info(pid)
    start_supervised!({Finch, name: Aperture.Push.Finch})
    fn req -> Sender.post(%{req | host: "127.0.0.1", port: port, scheme: :http}) end
  end

  test "queue and provider share a twelve-hour deadline, including retries" do
    transport = provider()
    :ok = Push.enable(sub("phone"))
    start = System.system_time(:second)
    {:ok, id, _} = Router.send_message("atlas", "operator", "private message")
    now = System.system_time(:second)
    job = Store.push({:next, now + 3})
    assert job.expires in (start + 43_200)..(now + 43_200)
    task = Task.async(fn -> Sender.deliver(job, transport) end)
    assert_receive {:ttl, ttl}, 2000
    assert ttl in (job.expires - System.system_time(:second))..(job.expires - now)
    assert_receive {:post, pid, _, true, true}
    send(pid, {:reply, 503})
    assert Task.await(task) == :retry
    :ok = Store.push({:finish, job, :retry, now + 3})
    assert %{id: ^id} = Store.push({:next, job.expires - 1})
    assert :idle = Store.push({:next, job.expires})
  end

  test "on restart the worker sends once per device, outside the chat path" do
    phone = sub("phone")
    for sub <- [phone, phone, sub("laptop")], do: assert(:ok = Push.enable(sub))
    {:ok, view, _} = live(build_conn(), "/")
    {:ok, id, _} = Router.send_message("atlas", "operator", "private message")
    refute_push_event(view, "chat:incoming", _, 100)
    start_supervised!({Worker, transport: provider()})
    topic = "msg-#{id}"
    assert_receive {:post, first, ^topic, true, true}, 5000
    # Response is deliberately held until a different message is committed.
    {:ok, reply, _} = Router.send_message("operator", "atlas", "still usable")
    assert Store.get(reply).body == "still usable"
    send(first, {:reply, 201})
    assert_receive {:post, second, ^topic, true, true}, 3000
    send(second, {:reply, 410})

    Aperture.FakeAgent.wait_until(
      fn ->
        Store.push({:next, System.system_time(:second)}) == :idle
      end,
      "worker did not drain"
    )

    refute_receive {:post, _, _, _, _}, 100
  end

  test "provider errors are classified by status and redirects never followed" do
    transport = provider()
    :ok = Push.enable(sub("phone"))
    {:ok, _, _} = Router.send_message("atlas", "operator", "private message")
    job = Store.push({:next, System.system_time(:second) + 5})

    for {status, expected} <- [{302, :drop}, {404, :gone}, {429, :retry}, {503, :retry}] do
      task = Task.async(fn -> Sender.deliver(job, transport) end)
      assert_receive {:post, pid, _, true, true}, 2000
      send(pid, {:reply, status})
      assert Task.await(task) == expected
    end

    assert :drop == Sender.deliver(%{job | endpoint: "http://localhost"}, transport)
    refute_receive {:post, _, _, _, _}, 100
  end
end
