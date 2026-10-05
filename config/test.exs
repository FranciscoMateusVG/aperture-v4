import Config

config :aperture,
  port: 4599,
  db_path: Path.join(System.tmp_dir!(), "aperture-test-#{System.os_time()}.db"),
  run_dir: Path.join(System.tmp_dir!(), "aperture-test-run-#{System.os_time()}"),
  codex_retry_ms: 50,
  codex_backoff_ms: [20, 50, 100, 200]

config :logger, level: :warning
