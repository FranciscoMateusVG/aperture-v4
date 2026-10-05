defmodule Aperture.Hub.Endpoint do
  @moduledoc """
  HTTP entry point (bound to 127.0.0.1).

    * `GET  /inbox`    upgrades to the agent WebSocket (receive side)
    * `POST /messages` sends a message: `{"from", "to", "body"}` (used by the MCP shim)
    * `GET  /agents`   names of currently connected agents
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
