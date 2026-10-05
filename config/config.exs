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
  # Codex agents share ~/.codex; every [mcp_servers.X] defined there is
  # disabled for them so they only get the aperture tools.
  codex_config: Path.expand("~/.codex/config.toml"),
  codex_wait_ms: 30_000,
  # BEADS: only the hub runs bd (Dolt credentials stay in the hub's env).
  # v3's location, so existing tasks carry over.
  beads_dir: Path.expand("~/.aperture/.beads"),
  bd_bin: System.find_executable("bd") || "/opt/homebrew/bin/bd",
  # v3's recall memory (BEADS memory bank, redacted + indexed by v3), read-only
  memory_index: Path.expand("~/.aperture/run/memory-index.json"),
  # extra environment for launched agents (tests use it)
  launch_env: %{}

import_config "#{config_env()}.exs"
