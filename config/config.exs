import Config

config :aperture,
  port: 4518,
  db_path: Path.expand("../data/aperture.db", __DIR__),
  run_dir: Path.expand("../data/run", __DIR__)

import_config "#{config_env()}.exs"
