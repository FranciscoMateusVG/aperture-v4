import Config

if config_env() != :test do
  config :aperture, :push_subject, System.get_env("APERTURE_PUSH_SUBJECT")

  case Integer.parse(System.get_env("APERTURE_UPLOAD_RESERVE_GIB", "5")) do
    {n, ""} when n >= 0 -> config :aperture, :upload_reserve_gib, n
    _ -> raise "APERTURE_UPLOAD_RESERVE_GIB must be a non-negative integer"
  end
end

# Set both only on the Serve host, in the hub's launch environment (launchd
# clears inherited variables). Never inherit a real Serve identity in tests.
{host, login, port} =
  if config_env() == :test do
    {"mini.example.ts.net", "operator@example.test", 0}
  else
    {System.get_env("APERTURE_SERVE_HOST"), System.get_env("APERTURE_SERVE_LOGIN"), 4519}
  end

local_origins = ["//127.0.0.1", "//localhost"]

if is_nil(host) and is_nil(login) do
  config :aperture, Aperture.Web.Endpoint, check_origin: local_origins
else
  unless is_binary(host) and host =~ ~r/\A[a-z0-9-]+(?:\.[a-z0-9-]+)+\z/ and
           is_binary(login) and login =~ ~r/\A[^\s,]+\z/ do
    raise "set both APERTURE_SERVE_HOST (bare DNS name) and APERTURE_SERVE_LOGIN or neither"
  end

  config :aperture, :remote_ui, host: host, login: login, port: port
  config :aperture, Aperture.Web.Endpoint, check_origin: local_origins ++ ["https://" <> host]
end
