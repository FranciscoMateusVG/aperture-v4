defmodule Aperture.Web.Upload do
  @moduledoc false
  import Plug.Conn

  # Resolve only opaque IDs linked to an operator conversation. Neither old DB
  # paths nor user-supplied display names participate in filesystem lookup.
  def serve(conn, id, mode) do
    with {:ok, file} <- Aperture.Chat.Uploads.fetch(id),
         true <- mode == :download or String.starts_with?(file.mime, "image/"),
         [name, size] when size == file.size <- Aperture.Store.operator_attachment(id) do
      conn
      |> disposition(mode, id, name)
      |> put_resp_content_type(file.mime, nil)
      |> put_resp_header("x-content-type-options", "nosniff")
      |> put_resp_header("content-security-policy", "default-src 'none'; sandbox")
      |> put_resp_header("cache-control", "private, no-store")
      |> send_file(200, file.path)
    else
      _ -> send_resp(conn, 404, "not found")
    end
  end

  defp disposition(conn, :image, _, _), do: conn

  defp disposition(conn, :download, id, name) do
    encoded = URI.encode(name, &URI.char_unreserved?/1)

    put_resp_header(
      conn,
      "content-disposition",
      ~s(attachment; filename="#{id}"; filename*=UTF-8''#{encoded})
    )
  end
end
