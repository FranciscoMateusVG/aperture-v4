defmodule Aperture.Web.ChatWriter do
  @moduledoc false
  @behaviour Phoenix.LiveView.UploadWriter
  alias Aperture.Chat.Uploads

  # UploadChannel caps actual bytes at each entry's declared client_size.
  # Check the entire selection before allowing even the first writer to open.
  def writer(name, _entry, socket) do
    entries = socket.assigns.uploads[name].entries
    {__MODULE__, Enum.map(entries, &{&1.client_name, &1.client_size})}
  end

  @impl true
  def init(files) do
    with :ok <- Uploads.preflight(files),
         {:ok, path} <- Uploads.temp_file(),
         {:ok, io} <- File.open(path, [:write, :binary]) do
      {:ok, %{path: path, io: io}}
    else
      {:error, :no_space} = error -> error
      _ -> {:error, :storage}
    end
  end

  @impl true
  def meta(state), do: %{path: state.path}

  @impl true
  def write_chunk(data, state) do
    case IO.binwrite(state.io, data) do
      :ok -> {:ok, state}
      _ -> {:error, :storage, state}
    end
  end

  @impl true
  def close(state, _reason) do
    case File.close(state.io) do
      :ok -> {:ok, state}
      _ -> {:error, :storage, state}
    end
  end
end
