import Config

config :aperture,
  port: 4518,
  db_path: Path.expand("../data/aperture.db", __DIR__),
  run_dir: Path.expand("../data/run", __DIR__),
  root: Path.expand("..", __DIR__),
  agents_dir: Path.expand("../agents", __DIR__),
  agent_overrides: Path.expand("../data/agents.json", __DIR__),
  # tmux session the agents run in; nil socket = your default tmux server
  tmux_session: "aperture-v4",
  tmux_socket: nil,
  claude_bin: "claude",
  codex_bin: "codex",
  # Codex agents share ~/.codex; these MCP servers (plus any [mcp_servers.X]
  # found in codex_config) are disabled so agents only get the aperture tools.
  codex_config: Path.expand("~/.codex/config.toml"),
  codex_disable_mcp: ["computer-use", "node_repl", "cua_repl", "codex_app"],
  codex_wait_ms: 30_000,
  # extra environment for launched agents (tests use it)
  launch_env: %{}

import_config "#{config_env()}.exs"
