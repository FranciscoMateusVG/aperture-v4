defmodule Aperture.Web.Upload do
  @moduledoc false
  import Plug.Conn

  # Both listeners resolve the same validated IDs, with different cache policies.
  def send_image(conn, id, cache_control) do
    case Aperture.Chat.Uploads.fetch(id) do
      {:ok, upload} ->
        conn
        |> put_resp_content_type(upload.mime, nil)
        |> put_resp_header("x-content-type-options", "nosniff")
        |> put_resp_header("content-security-policy", "default-src 'none'; sandbox")
        |> put_resp_header("cache-control", cache_control)
        |> send_file(200, upload.path)

      :error ->
        send_resp(conn, 404, "not found")
    end
  end
end
