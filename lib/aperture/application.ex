defmodule Aperture.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Registry, keys: :unique, name: Aperture.Connections},
      {Phoenix.PubSub, name: Aperture.PubSub},
      {Aperture.Store, path: Application.fetch_env!(:aperture, :db_path)},
      {Registry, keys: :unique, name: Aperture.Codex.Bridges},
      {DynamicSupervisor, name: Aperture.Codex.Supervisor, strategy: :one_for_one},
      Aperture.Presence,
      Aperture.Launcher,
      Aperture.Teams,
      Supervisor.child_spec(
        {Bandit,
         plug: Aperture.Hub.Endpoint,
         ip: {127, 0, 0, 1},
         port: Application.fetch_env!(:aperture, :port),
         startup_log: false},
        id: :endpoint
      )
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: Aperture.Supervisor)
  end
end
