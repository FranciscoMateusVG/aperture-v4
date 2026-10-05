defmodule Aperture.Hub.Endpoint do
  @moduledoc """
  HTTP entry point (bound to 127.0.0.1).

    * `GET  /inbox`    upgrades to the agent WebSocket (receive side)
    * `POST /messages` sends a message: `{"from", "to", "body"}` (used by the MCP shim)
    * `GET  /agents`   names of currently connected agents
    * `GET  /presence` every defined agent: harness, model, offline/idle/busy
    * `POST /presence/:agent` `{"state": "busy"|"idle"}` (Claude Code hooks)
    * `POST /agents/:name/config` `{"harness"?, "model"?}` saves and restarts that agent
    * `POST /agents/:name/restart`
    * `POST /beads/:op` `{"from", ...}` BEADS task ops (create, list, show, claim, update, close)
    * `POST /recall` `{"query", "k"?}` and `POST /recall/full` `{"key"}`: v3's recall memory, read-only
    * `POST /codex/bridges` `{"agent", "socket"}` starts a Codex bridge
    * `DELETE /codex/bridges/:agent` stops it
    * `GET  /health`
  """
  use Plug.Router

  plug(:match)
  plug(Plug.Parsers, parsers: [:json], json_decoder: JSON, pass: ["*/*"])
  plug(:dispatch)

  get "/inbox" do
    conn
    |> WebSockAdapter.upgrade(Aperture.Hub.Socket, [], timeout: 60_000)
    |> halt()
  end

  post "/messages" do
    case conn.body_params do
      %{"from" => from, "to" => to, "body" => body}
      when is_binary(from) and from != "" and is_binary(to) and to != "" and is_binary(body) ->
        {:ok, id, status} = Aperture.Router.send_message(from, to, body)
        json(conn, 200, %{id: id, status: status})

      _ ->
        json(conn, 400, %{error: "expected from, to, body"})
    end
  end

  get "/agents" do
    json(conn, 200, %{agents: Enum.sort(Aperture.Router.connected_agents())})
  end

  get "/presence" do
    agents =
      for a <- Aperture.Agents.list() do
        %{
          name: a.name,
          display: a.display,
          role: a.role,
          harness: a.harness,
          model: a.model,
          state: Aperture.Presence.state(a.name)
        }
      end

    json(conn, 200, %{agents: agents})
  end

  post "/presence/:agent" do
    case conn.body_params do
      %{"state" => state} when state in ["busy", "idle"] ->
        if Aperture.Router.valid_name?(agent),
          do: Aperture.Presence.set(agent, String.to_existing_atom(state))

        json(conn, 200, %{agent: agent, state: state})

      _ ->
        json(conn, 400, %{error: "expected state: busy | idle"})
    end
  end

  post "/agents/:name/config" do
    opts =
      [harness: conn.body_params["harness"], model: conn.body_params["model"]]
      |> Enum.reject(fn {_key, value} -> is_nil(value) end)

    case Aperture.Agents.set(name, opts) do
      {:ok, agent} ->
        Task.start(fn -> Aperture.Launcher.restart_agent(name) end)

        json(conn, 202, %{
          agent: name,
          harness: agent.harness,
          model: agent.model,
          status: "restarting"
        })

      {:error, reason} ->
        json(conn, 400, %{error: to_string(reason)})
    end
  end

  post "/agents/:name/restart" do
    if Aperture.Agents.get(name) do
      Task.start(fn -> Aperture.Launcher.restart_agent(name) end)
      json(conn, 202, %{agent: name, status: "restarting"})
    else
      json(conn, 404, %{error: "unknown agent"})
    end
  end

  post "/beads/:op" do
    case Aperture.Beads.run(op, conn.body_params["from"], conn.body_params) do
      {:ok, result} -> json(conn, 200, %{result: result})
      {:error, reason} -> json(conn, 422, %{error: reason})
    end
  end

  post "/recall" do
    k = if is_integer(conn.body_params["k"]), do: conn.body_params["k"], else: 5

    case Aperture.Recall.search(conn.body_params["query"], k) do
      {:ok, items} -> json(conn, 200, %{result: items})
      {:error, reason} -> json(conn, 422, %{error: reason})
    end
  end

  post "/recall/full" do
    case Aperture.Recall.full(conn.body_params["key"]) do
      {:ok, memory} -> json(conn, 200, %{result: memory})
      {:error, reason} -> json(conn, 422, %{error: reason})
    end
  end

  post "/codex/bridges" do
    case conn.body_params do
      %{"agent" => agent, "socket" => socket} ->
        case Aperture.Codex.start_bridge(agent, socket) do
          {:ok, _pid} -> json(conn, 200, %{agent: agent, status: "started"})
          {:error, reason} -> json(conn, 400, %{error: inspect(reason)})
        end

      _ ->
        json(conn, 400, %{error: "expected agent, socket"})
    end
  end

  delete "/codex/bridges/:agent" do
    case Aperture.Codex.stop_bridge(agent) do
      :ok -> json(conn, 200, %{agent: agent, status: "stopped"})
      {:error, :not_found} -> json(conn, 404, %{error: "no bridge for #{agent}"})
    end
  end

  get "/health" do
    send_resp(conn, 200, "ok")
  end

  match _ do
    send_resp(conn, 404, "not found")
  end

  defp json(conn, status, data) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(status, JSON.encode!(data))
  end
end
