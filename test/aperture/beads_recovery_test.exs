defmodule Aperture.BeadsRecoveryTest do
  use ExUnit.Case, async: false
  import ExUnit.CaptureLog

  setup do
    dir = Path.join(System.tmp_dir!(), "bd-recovery-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    keys = [:beads_dir, :bd_bin, :bd_timeout_ms, :bd_queue_timeout_ms]
    original = Map.new(keys, &{&1, Application.get_env(:aperture, &1)})
    Application.put_env(:aperture, :beads_dir, dir)

    Application.put_env(
      :aperture,
      :bd_bin,
      Path.expand("../support/bin/fake-bd-delayed", __DIR__)
    )

    Application.put_env(:aperture, :bd_timeout_ms, 1_000)
    Application.put_env(:aperture, :bd_queue_timeout_ms, 5_000)

    on_exit(fn ->
      for {k, v} <- original do
        if v == nil,
          do: Application.delete_env(:aperture, k),
          else: Application.put_env(:aperture, k, v)
      end

      File.rm_rf!(dir)
    end)

    old_level = Logger.level()
    Logger.configure(level: :info)
    on_exit(fn -> Logger.configure(level: old_level) end)
    behavior(dir, %{})
    %{dir: dir}
  end

  defp behavior(dir, config),
    do: File.write!(Path.join(dir, "behavior.json"), JSON.encode!(config))

  defp events(dir) do
    File.read!(Path.join(dir, "events.jsonl"))
    |> String.split("\n", trim: true)
    |> Enum.map(&JSON.decode!/1)
  end

  test "write + JSON + slow exit is indeterminate with readback, never a create retry", %{
    dir: dir
  } do
    behavior(dir, %{delays: %{create: 1_500}})

    log =
      capture_log([level: :info], fn ->
        assert {:indeterminate, result} =
                 Aperture.Beads.run("create", "peppy", %{"title" => "PAYLOAD-MUST-NOT-BE-LOGGED"})

        assert result["outcome"] == "indeterminate"
        assert result["task_id"] == "ap-delayed"
        assert result["retry_safe"] == false
        assert result["readback"]["status"] == "observed"
        assert result["readback"]["task"]["id"] == "ap-delayed"
      end)

    starts = Enum.filter(events(dir), &(&1["event"] == "start"))
    assert Enum.map(starts, & &1["op"]) == ["create", "show"]
    assert hd(starts)["exportAuto"] == nil
    assert List.last(starts)["exportAuto"] == "false"
    refute Enum.any?(events(dir), &(&1["event"] == "OVERLAP"))
    assert log =~ "os_pid="
    assert log =~ "elapsed_ms="
    refute log =~ "PAYLOAD-MUST-NOT-BE-LOGGED"
    refute log =~ "ap-delayed"
  end

  test "timeout without a create receipt remains unknown and never searches by title", %{dir: dir} do
    behavior(dir, %{delays: %{create: 1_500}, noOutput: true})
    assert {:indeterminate, r} = Aperture.Beads.run("create", "peppy", %{"title" => "unknown"})
    assert r["task_id"] == nil
    assert r["readback"]["status"] == "unavailable"
    assert Enum.count(events(dir), &(&1["event"] == "start")) == 1
  end

  test "append-note timeout reads the known id without appending twice", %{dir: dir} do
    behavior(dir, %{delays: %{update: 1_500}})

    assert {:indeterminate, r} =
             Aperture.Beads.run("update", "peppy", %{"id" => "ap-delayed", "notes" => "once"})

    assert r["readback"]["task"]["notes"] == "once"
    assert Enum.count(events(dir), &(&1["event"] == "start" && &1["op"] == "update")) == 1
  end

  test "normal calls and TeamTasks poll share the same serial queue", %{dir: dir} do
    behavior(dir, %{delays: %{list: 120}})
    tasks = for _ <- 1..3, do: Task.async(fn -> Aperture.Beads.run("list", "peppy", %{}) end)
    poll = Task.async(fn -> Aperture.Web.TeamTasks.refresh() end)
    for t <- tasks, do: assert({:ok, _} = Task.await(t, 5_000))
    assert :ok == Task.await(poll, 5_000)
    refute Enum.any?(events(dir), &(&1["event"] == "OVERLAP"))
    assert Enum.count(events(dir), &(&1["event"] == "start")) == 4
    assert Enum.all?(events(dir), &(&1["exportAuto"] == "false"))
  end

  test "readback timeout does not turn a write into a retryable failure", %{dir: dir} do
    behavior(dir, %{delays: %{close: 1_500, show: 1_500}})

    assert {:indeterminate, r} =
             Aperture.Beads.run("close", "peppy", %{"id" => "ap-delayed", "reason" => "done"})

    assert r["readback"]["status"] == "unavailable"
    assert r["retry_safe"] == false

    assert Enum.map(Enum.filter(events(dir), &(&1["event"] == "start")), & &1["op"]) == [
             "close",
             "show"
           ]
  end

  test "a timed out read is an error even with complete JSON, not a mutation outcome", %{dir: dir} do
    behavior(dir, %{delays: %{list: 1_500}})
    assert {:error, "bd read timed out" <> _} = Aperture.Beads.run("list", "peppy", %{})
  end

  test "a queued expired mutation never starts", %{dir: dir} do
    behavior(dir, %{delays: %{list: 180}})
    Application.put_env(:aperture, :bd_queue_timeout_ms, 30)
    reader = Task.async(fn -> Aperture.Beads.run("list", "peppy", %{}) end)
    wait_started(dir)

    assert {:error, "bd queue wait exceeded; command not started"} =
             Aperture.Beads.run("create", "peppy", %{"title" => "must not run"})

    assert {:ok, _} = Task.await(reader)
    refute File.exists?(Path.join(dir, "task.json"))
  end

  test "HTTP/MCP preserves the indeterminate outcome and readback, not generic success", %{
    dir: dir
  } do
    behavior(dir, %{delays: %{create: 1_500}})
    script = Path.join(Application.fetch_env!(:aperture, :root), "bin/aperture-mcp.mjs")

    input =
      JSON.encode!(%{
        jsonrpc: "2.0",
        id: 1,
        method: "tools/call",
        params: %{name: "create_task", arguments: %{title: "delayed"}}
      }) <> "\n"

    {out, 0} =
      System.cmd(
        "sh",
        [
          "-c",
          ~s(printf '%s' "$REQS" | node "$0" --agent peppy --hub "$1"),
          script,
          "http://127.0.0.1:#{Application.fetch_env!(:aperture, :port)}"
        ],
        env: [{"REQS", input}]
      )

    reply = JSON.decode!(String.trim(out))
    assert reply["result"]["isError"]
    result = JSON.decode!(hd(reply["result"]["content"])["text"])
    assert result["outcome"] == "indeterminate"
    assert result["readback"]["status"] == "observed"
    assert result["retry_safe"] == false
  end

  test "TERM-resistant CLI is reaped before readback and the next command", %{dir: dir} do
    behavior(dir, %{delays: %{create: 10_000}, ignoreTerm: true})
    started = System.monotonic_time(:millisecond)
    assert {:indeterminate, r} = Aperture.Beads.run("create", "peppy", %{"title" => "stubborn"})
    assert System.monotonic_time(:millisecond) - started < 4_000
    assert r["readback"]["status"] == "observed"
    refute Enum.any?(events(dir), &(&1["event"] == "OVERLAP"))
    pid = Enum.find(events(dir), &(&1["event"] == "start" && &1["op"] == "create"))["pid"]
    assert {_, 1} = System.cmd("/bin/kill", ["-0", to_string(pid)], stderr_to_stdout: true)
    assert {:ok, _} = Aperture.Beads.run("list", "peppy", %{})
  end

  defp wait_started(dir, attempts \\ 100)
  defp wait_started(_dir, 0), do: flunk("CLI did not start")

  defp wait_started(dir, attempts) do
    if File.exists?(Path.join(dir, "events.jsonl")) do
      :ok
    else
      Process.sleep(10)
      wait_started(dir, attempts - 1)
    end
  end
end
