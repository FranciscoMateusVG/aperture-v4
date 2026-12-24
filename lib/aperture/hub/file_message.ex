defmodule Aperture.Hub.FileMessage do
  @moduledoc """
  Local shim only. A bounded JSON manifest, then one multipart part per file.
  The current launcher receipt binds a shim to its sender across hub restarts.
  This is not isolation from another process with access to the same account.
  """
  import Plug.Conn
  alias Aperture.{Agents, Chat, Launcher}
  alias Aperture.Chat.Uploads

  @meta [length: 65_536, read_length: 65_536]

  def receive_files(conn) do
    with :ok <- authorized(conn),
         [agent] <- get_req_header(conn, "x-aperture-agent"),
         [type] <- get_req_header(conn, "content-type"),
         {:ok, "multipart", "form-data", %{"boundary" => boundary}}
         when byte_size(boundary) in 1..70 <- Plug.Conn.Utils.content_type(type),
         {:ok, _, conn} <- read_part_headers(conn, @meta),
         {:ok, json, conn} when byte_size(json) <= 65_536 <- read_part_body(conn, @meta),
         {:ok, %{"body" => body, "files" => [_ | _] = files}} when is_binary(body) <-
           JSON.decode(json),
         entries = for(%{"name" => n, "size" => s} <- files, do: {n, s}),
         true <- length(entries) == length(files),
         :ok <- Uploads.preflight(entries),
         {:ok, temps, conn} <- read_files(conn, entries, []),
         :ok <- authorized(conn) do
      staged = Enum.map(temps, fn {path, name} -> Uploads.store_file(path, name) end)
      {conn, Chat.deliver_staged(agent, "operator", body, staged)}
    else
      {:error, reason}
      when reason in [
             :forbidden,
             :no_space,
             :too_large,
             :too_many_files,
             :batch_too_large,
             :invalid_name,
             :storage
           ] ->
        {conn, {:error, reason}}

      _ ->
        {conn, {:error, :bad_type}}
    end
  end

  defp authorized(conn) do
    with [agent] <- get_req_header(conn, "x-aperture-agent"),
         [id] <- get_req_header(conn, "x-aperture-run"),
         %{team: nil} <- Agents.get(agent),
         %{state: :started, run_id: ^id} <- Launcher.lifecycle(agent) do
      :ok
    else
      _ -> {:error, :forbidden}
    end
  end

  defp read_files(conn, [], acc) do
    case read_part_headers(conn, @meta) do
      {:done, conn} -> {:ok, Enum.reverse(acc), conn}
      _ -> {:error, :bad_type}
    end
  end

  defp read_files(conn, [{name, size} | more], acc) do
    with {:ok, _, conn} <- read_part_headers(conn, @meta),
         {:ok, path} <- Uploads.temp_file(),
         {:ok, {:ok, conn}} <- File.open(path, [:write, :binary], &write_part(conn, &1, size)) do
      read_files(conn, more, [{path, name} | acc])
    else
      _ -> {:error, :storage}
    end
  end

  defp write_part(conn, io, remaining) do
    with {status, data, conn} when status in [:ok, :more] and byte_size(data) <= remaining <-
           read_part_body(conn, length: 262_144, read_length: 65_536),
         :ok <- IO.binwrite(io, data) do
      case {status, remaining - byte_size(data)} do
        {:ok, 0} -> {:ok, conn}
        {:more, n} -> write_part(conn, io, n)
        _ -> :error
      end
    else
      _ -> :error
    end
  end
end
