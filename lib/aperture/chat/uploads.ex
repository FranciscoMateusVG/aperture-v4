defmodule Aperture.Chat.Uploads do
  @moduledoc """
  Shared attachment policy. Files are private until linked by Store.insert/4.
  Names are display metadata only; all storage keys are generated here.
  """
  @mib 1024 * 1024
  @images ~w(png jpg webp gif)
  @text ~w(md txt csv)
  @types %{
    "png" => "image/png",
    "jpg" => "image/jpeg",
    "webp" => "image/webp",
    "gif" => "image/gif",
    "pdf" => "application/pdf",
    "zip" => "application/zip",
    "docx" => "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    "xlsx" => "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    "txt" => "text/plain",
    "csv" => "text/csv",
    "md" => "text/markdown"
  }
  @id_re ~r/\A[0-9a-f]{32}\.(png|jpg|webp|gif|pdf|zip|md|txt|csv|docx|xlsx)\z/
  @type t :: %{
          optional(:name) => String.t(),
          id: String.t(),
          url: String.t(),
          path: Path.t(),
          mime: String.t(),
          size: integer()
        }
  @type error ::
          :too_large
          | :bad_type
          | :invalid_name
          | :no_space
          | :batch_too_large
          | :too_many_files
          | :storage
  def max_bytes, do: 10 * @mib
  def max_file_bytes, do: 50 * @mib
  def dir, do: Application.fetch_env!(:aperture, :uploads_dir)

  def error_text(:too_large), do: "maximum 50 MiB per file, 10 MiB per image"
  def error_text(:batch_too_large), do: "maximum 150 MiB per message"
  def error_text(:too_many_files), do: "maximum six files per message"
  def error_text(:invalid_name), do: "use a plain filename, not a path"

  def error_text(:no_space),
    do: "Not enough verified disk space. Keep #{reserve()} GiB free on the hub."

  def error_text(:storage), do: "could not store file"
  def error_text(reason) when is_binary(reason), do: reason

  def error_text(_),
    do: "file does not match PDF, ZIP, DOCX, XLSX, MD, TXT, CSV, PNG, JPEG, WebP or GIF"

  defp reserve, do: Application.get_env(:aperture, :upload_reserve_gib, 5)

  # Plug owns cleanup on disconnect. Make the empty file private before writing.
  def temp_file do
    with {:ok, path} <- Plug.Upload.random_file("chat"),
         :ok <- File.chmod(path, 0o600) do
      {:ok, path}
    else
      _ -> {:error, :storage}
    end
  end

  # Allow for both the temporary upload and the private stored copy.
  def preflight(files) do
    with :ok <- validate_batch(files), do: space(2 * Enum.sum_by(files, &elem(&1, 1)))
  end

  # df reads available blocks on the filesystem actually holding the uploads.
  def space(bytes) do
    with :ok <- File.mkdir_p(dir()),
         {output, 0} <- System.cmd("/bin/df", ["-Pk", dir()], stderr_to_stdout: true),
         [_, _, _, available | _] <-
           output |> String.split("\n", trim: true) |> List.last() |> String.split(),
         {kb, ""} <- Integer.parse(available),
         true <- kb * 1024 >= reserve() * 1024 * @mib + bytes do
      :ok
    else
      _ -> {:error, :no_space}
    end
  rescue
    _ -> {:error, :no_space}
  end

  def validate_batch(files) do
    cond do
      length(files) > 6 ->
        {:error, :too_many_files}

      Enum.any?(files, fn {name, _} -> not valid_name?(name) end) ->
        {:error, :invalid_name}

      Enum.any?(files, fn {name, _} -> not Map.has_key?(@types, ext(name)) end) ->
        {:error, :bad_type}

      Enum.any?(files, fn {name, n} -> not is_integer(n) or n <= 0 or n > limit(name) end) ->
        {:error, :too_large}

      Enum.sum_by(files, &elem(&1, 1)) > 150 * @mib ->
        {:error, :batch_too_large}

      true ->
        :ok
    end
  end

  defp valid_name?(name) do
    is_binary(name) and byte_size(name) in 1..255 and String.valid?(name) and
      not String.starts_with?(name, ".") and not Regex.match?(~r/[\\\/\p{C}]/u, name)
  end

  defp ext(name) do
    case String.downcase(Path.extname(name)) do
      ".jpeg" -> "jpg"
      "." <> ext -> ext
      _ -> ""
    end
  end

  defp limit(name), do: if(ext(name) in @images, do: max_bytes(), else: max_file_bytes())

  # Legacy image-only calls have no client filename: infer from magic bytes.
  def store_file(tmp, name \\ nil) do
    with {:ok, %{type: :regular, size: size}} <- File.lstat(tmp),
         :ok <- if(name, do: validate_batch([{name, size}]), else: image_size(size)),
         :ok <- space(size),
         {:ok, prefix} <- File.open(tmp, [:read, :binary], &IO.binread(&1, 16)),
         ext when is_binary(ext) <- sniff(prefix, name),
         true <- if(name, do: ext(name) == ext, else: ext in @images),
         true <- ext not in @text or utf8_text?(tmp) do
      persist(ext, size, name, fn io ->
        case File.copy(tmp, io, size + 1) do
          {:ok, ^size} -> :ok
          _ -> :error
        end
      end)
    else
      {:error, reason} when reason in [:too_large, :no_space, :invalid_name] -> {:error, reason}
      _ -> {:error, :bad_type}
    end
  rescue
    File.Error -> {:error, :storage}
  end

  defp image_size(n), do: if(n > max_bytes(), do: {:error, :too_large}, else: :ok)

  def store_binary(data) when is_binary(data) do
    with :ok <- image_size(byte_size(data)),
         ext when ext in @images <- sniff(data, nil),
         :ok <- space(byte_size(data)) do
      persist(ext, byte_size(data), nil, &IO.binwrite(&1, data))
    else
      nil -> {:error, :bad_type}
      {:error, _} = error -> error
      _ -> {:error, :bad_type}
    end
  end

  defp persist(ext, size, name, write) do
    id = Base.encode16(:crypto.strong_rand_bytes(16), case: :lower) <> "." <> ext
    path = Path.join(dir(), id)

    case File.open(path, [:write, :exclusive, :binary]) do
      {:ok, io} ->
        result = with :ok <- File.chmod(path, 0o600), do: write.(io)

        if File.close(io) == :ok and result == :ok do
          file = info(id, path, size)
          {:ok, if(name, do: Map.put(file, :name, name), else: file)}
        else
          File.rm(path)
          {:error, :storage}
        end

      _ ->
        {:error, :storage}
    end
  end

  # A multibyte character can straddle two chunks. Never load a 50 MiB
  # text file into the LiveView process just to validate its encoding.
  defp utf8_text?(path) do
    File.stream!(path, 64 * 1024)
    |> Enum.reduce_while("", fn chunk, tail ->
      case :unicode.characters_to_binary(tail <> chunk) do
        text when is_binary(text) ->
          if String.contains?(text, <<0>>), do: {:halt, false}, else: {:cont, ""}

        {:incomplete, text, rest} ->
          if String.contains?(text, <<0>>), do: {:halt, false}, else: {:cont, rest}

        _ ->
          {:halt, false}
      end
    end) == ""
  end

  def fetch(id) do
    with {:ok, path} <- path(id),
         {:ok, %{type: :regular, size: size, links: 1}} <- File.lstat(path) do
      {:ok, info(id, path, size)}
    else
      _ -> :error
    end
  end

  def path(id) when is_binary(id) do
    if Regex.match?(@id_re, id), do: {:ok, Path.join(dir(), id)}, else: :error
  end

  def path(_), do: :error
  def mime(id), do: Map.fetch!(@types, ext(id))

  def url(id), do: if(ext(id) in @images, do: "/uploads/" <> id, else: "/downloads/" <> id)

  defp info(id, path, size),
    do: %{id: id, url: url(id), path: path, mime: mime(id), size: size}

  defp sniff(<<0x89, "PNG", 0x0D, 0x0A, 0x1A, 0x0A, _::binary>>, _), do: "png"
  defp sniff(<<0xFF, 0xD8, 0xFF, _::binary>>, _), do: "jpg"
  defp sniff(<<"GIF8", v, "a", _::binary>>, _) when v in [?7, ?9], do: "gif"
  defp sniff(<<"RIFF", _::32, "WEBP", _::binary>>, _), do: "webp"
  defp sniff(<<"%PDF-", _::binary>>, _), do: "pdf"
  # Office formats are ZIP containers. Never unpack them or render them inline.
  defp sniff(<<"PK", tag::16, _::binary>>, name) when tag in [0x0304, 0x0506] do
    if is_binary(name) and ext(name) in ~w(docx xlsx), do: ext(name), else: "zip"
  end

  defp sniff(data, name) when is_binary(data) and is_binary(name),
    do: if(ext(name) in @text, do: ext(name))

  defp sniff(_, _), do: nil
end
