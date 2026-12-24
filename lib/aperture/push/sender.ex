defmodule Aperture.Push.Sender do
  @moduledoc """
  Allow browser push services only. Use the audited encryption and VAPID APIs,
  not WebPush.send/3: it logs untrusted provider response bodies on failure.
  """
  alias WebPush.{Subscription, Encryption, Vapid}

  @endpoint ~r{\Ahttps://(?:web\.push\.apple\.com/|fcm\.googleapis\.com/(?:fcm/send|wp)/|updates\.push\.services\.mozilla\.com/wpush/v[12]/)[a-zA-Z0-9_:-][a-zA-Z0-9_.:~-]*\z}

  def valid?(%Subscription{endpoint: url, p256dh: dh, auth: auth}) do
    with true <- byte_size(url) <= 4096 and Regex.match?(@endpoint, url),
         true <- byte_size(dh) == 87 and byte_size(auth) == 22,
         {:ok, <<4, _::512>> = point} <- Base.url_decode64(dh, padding: false),
         {:ok, <<_::128>>} <- Base.url_decode64(auth, padding: false) do
      # Verify the browser point with OTP before accepting the subscription.
      {_, ephemeral} = :crypto.generate_key(:ecdh, :prime256v1)
      is_binary(:crypto.compute_key(:ecdh, point, ephemeral, :prime256v1))
    else
      _ -> false
    end
  rescue
    _ -> false
  end

  def payload(job), do: %{agent: job.agent, id: job.id}

  def deliver(job, transport \\ &post/1) do
    sub = struct!(Subscription, Map.take(job, [:endpoint, :p256dh, :auth]))
    ttl = job.expires - System.system_time(:second)

    if ttl > 0 and Aperture.Router.valid_name?(job.agent) and valid?(sub) do
      bytes = Encryption.encrypt(JSON.encode!(payload(job)), sub.p256dh, sub.auth)

      headers = [
        {"authorization", Vapid.authorization_header(sub.endpoint)},
        {"content-encoding", "aes128gcm"},
        {"content-type", "application/octet-stream"},
        {"ttl", Integer.to_string(ttl)},
        {"topic", "msg-#{job.id}"}
      ]

      transport.(Finch.build(:post, sub.endpoint, headers, bytes))
    else
      :drop
    end
  rescue
    _ -> :retry
  catch
    :exit, _ -> :retry
  end

  # One request only. No redirects; discard the response body and all headers.
  def post(request) do
    case Finch.stream(
           request,
           Aperture.Push.Finch,
           nil,
           fn
             {:status, status}, _ -> status
             _, acc -> acc
           end,
           pool_timeout: 2_000,
           receive_timeout: 5_000,
           request_timeout: 10_000
         ) do
      {:ok, status} when status in 200..299 -> :ok
      {:ok, status} when status in [404, 410] -> :gone
      {:ok, status} when status in [408, 429] or status in 500..599 -> :retry
      {:ok, _} -> :drop
      _ -> :retry
    end
  end
end
