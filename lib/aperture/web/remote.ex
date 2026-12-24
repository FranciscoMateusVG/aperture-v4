defmodule Aperture.Web.Remote do
  @moduledoc """
  The UI-only upstream for HTTPS Tailscale Serve. Trust the local machine:
  Serve replaces identity headers, but a local process can supply its own.
  Never expose this socket off loopback or route it through Web.Front.
  """
  @behaviour Plug
  import Plug.Conn

  @socket "/live/websocket"
  @page ~w(/ /manifest.webmanifest /sw.js /offline.html /assets/app.css /assets/app.js
           /assets/vendor/phoenix.min.js /assets/vendor/phoenix_live_view.min.js)

  @impl true
  def init(opts) do
    host = Keyword.fetch!(opts, :host)
    %{host: host, login: Keyword.fetch!(opts, :login), origin: "https://" <> host}
  end

  @impl true
  def call(conn, opts) do
    # Check the raw authority too: conn.host alone loses the port.
    if conn.host == opts.host and get_req_header(conn, "host") == [opts.host] and
         get_req_header(conn, "tailscale-user-login") == [opts.login] and
         valid_origin?(conn, opts.origin) do
      # TLS terminates at Serve. Plug uses scheme to mark session cookies Secure.
      dispatch(%{conn | scheme: :https, port: 443})
    else
      send_resp(conn, 403, "forbidden")
    end
  end

  defp valid_origin?(conn, origin) do
    case get_req_header(conn, "origin") do
      [^origin] -> true
      [] -> conn.request_path != @socket and get_req_header(conn, "upgrade") == []
      _ -> false
    end
  end

  defp dispatch(%{method: "GET", request_path: path} = conn) do
    case path do
      @socket -> Aperture.Web.Endpoint.call(conn, [])
      path when path in @page -> Aperture.Web.Endpoint.call(conn, [])
      "/icons/" <> _ -> Aperture.Web.Endpoint.call(conn, [])
      "/uploads/" <> id -> Aperture.Web.Upload.serve(conn, id, :image)
      "/downloads/" <> id -> Aperture.Web.Upload.serve(conn, id, :download)
      "/health" -> send_resp(conn, 200, "ok")
      _ -> send_resp(conn, 404, "not found")
    end
  end

  defp dispatch(conn), do: send_resp(conn, 404, "not found")
end
