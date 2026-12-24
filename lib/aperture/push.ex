defmodule Aperture.Push do
  @moduledoc "Opt-in Web Push. The contact is disclosed to push providers; never infer it from Serve."
  alias Aperture.Store
  alias Aperture.Push.{Sender, Worker}
  require Logger

  def children do
    Application.delete_env(:web_push, :vapid)
    subject = Application.get_env(:aperture, :push_subject)
    path = Path.expand("~/.aperture/push/vapid.json")

    cond do
      is_nil(subject) or is_nil(Application.get_env(:aperture, :remote_ui)) ->
        []

      configure(subject, path) == :ok ->
        [{Finch, name: Aperture.Push.Finch}, Worker]

      true ->
        Logger.warning("Push disabled: check contact and private VAPID file")
        []
    end
  end

  def configure(subject, path) do
    with true <- contact?(subject),
         :ok <- File.mkdir_p(Path.dirname(path)),
         {:ok, %{type: :directory}} <- File.lstat(Path.dirname(path)),
         :ok <- File.chmod(Path.dirname(path), 0o700),
         :ok <- ensure_key(path),
         {:ok, %{type: :regular, links: 1, mode: mode}} <- File.lstat(path),
         true <- Bitwise.band(mode, 0o777) == 0o600,
         {:ok, contents} <- File.read(path),
         {:ok, %{"public_key" => pub, "private_key" => priv}} <- JSON.decode(contents),
         {point, _} <-
           :crypto.generate_key(:ecdh, :prime256v1, Base.url_decode64!(priv, padding: false)),
         true <- Base.url_encode64(point, padding: false) == pub do
      Application.put_env(:web_push, :vapid, public_key: pub, private_key: priv, subject: subject)
    else
      _ -> :error
    end
  rescue
    _ -> :error
  end

  defp contact?("mailto:" <> email), do: email =~ ~r/\A[^\s@?#]+@[^\s@?#]+\.[^\s@?#]+\z/

  defp contact?("https://" <> _ = url) do
    case URI.new(url) do
      {:ok, %{host: h, userinfo: nil}} when is_binary(h) and h != "" -> true
      _ -> false
    end
  end

  defp contact?(_), do: false

  defp ensure_key(path) do
    case File.open(path, [:write, :exclusive, :binary], fn io ->
           with :ok <- File.chmod(path, 0o600) do
             IO.binwrite(io, JSON.encode!(WebPush.Vapid.generate_keypair()))
           end
         end) do
      {:ok, :ok} -> :ok
      {:error, :eexist} -> :ok
      _ -> :error
    end
  end

  def public_key, do: Application.get_env(:web_push, :vapid, [])[:public_key]

  def enable(map) do
    with key when is_binary(key) <- public_key(),
         {:ok, sub} <- WebPush.Subscription.from_map(map),
         true <- Sender.valid?(sub) do
      Store.push({:enable, sub})
    else
      _ -> :error
    end
  end

  def disable(endpoint) when is_binary(endpoint) and byte_size(endpoint) <= 4096,
    do: Store.push({:disable, endpoint})

  def disable(_), do: :error
end
