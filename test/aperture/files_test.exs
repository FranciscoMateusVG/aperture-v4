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
      assert [_, %{id: sent, body: "", attachments: [doc, image]}] = Chat.history(name)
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

  test "MCP rejects unsafe files, stale sender and mixed invalid batches without partial delivery" do
    {name, dir, client, _} = launch("claude")
    File.write!(Path.join(dir, "ok.md"), "# Hi")
    File.write!(Path.join(dir, "bad.pdf"), @png)
    File.write!(Path.join(dir, "bad.md"), <<255>>)
    File.ln_s!("ok.md", Path.join(dir, "link.md"))
    before = Path.wildcard(Path.join(Uploads.dir(), "*"))

    for files <- [
          ["ok.md", "bad.pdf"],
          ["bad.md"],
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
