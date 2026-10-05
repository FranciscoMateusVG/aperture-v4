# Aperture v4 — M1 spike

The message hub from the v4 spec, the Claude-side clients, and the Codex bridge.
Messages are stored in SQLite before they are pushed, every push is acked,
and anything unacked is replayed in order when the agent reconnects.

## Run it

```bash
brew install elixir node   # Elixir 1.18+, Node 22+
mix deps.get
mix test                   # 21 integration tests, ~5 seconds
mix run --no-halt          # hub on 127.0.0.1:4518 (v3 keeps 4517)
```

Run scripts as `bash scripts/...` and clients as `node bin/...`, so nothing
depends on execute bits surviving a zip.

## Real smoke tests

```bash
bash scripts/smoke-claude.sh   # glados + wheatley, both Claude Code
bash scripts/smoke-codex.sh    # glados (Claude Code) + wheatley (Codex)
tmux attach -t aperture-v4
bash scripts/smoke-codex.sh --kill
```

Approve the Monitor and MCP prompts in the `glados` pane. Pass = the `glados`
window shows `[aperture] message #N from wheatley: pong ...`.

The Codex smoke uses your normal `~/.codex` login for both Wheatley's app-server
and viewing pane. A generated `data/run/wheatley-launch.sh` passes per-process
overrides for `approval_policy = "never"`, `sandbox_mode = "workspace-write"`,
and Aperture's MCP tools. Other effective MCP servers are disabled with
`mcp_servers.<name>.enabled=false`; a preflight verifies only Aperture is enabled.
Your credentials and user configuration are not copied or changed.

`data/run/wheatley.thread-id` records Wheatley's owned thread and survives
`--kill` and restart. Startup waits for Wheatley in `/agents` before reading
that file and opening the pane. A new agent name starts with its own record.

## Layout

| File | What it does |
| --- | --- |
| `lib/aperture/application.ex` | Supervision tree: connection registry, store, HTTP endpoint |
| `lib/aperture/store.ex` | SQLite message log: insert, ack, unacked-in-order |
| `lib/aperture/router.ex` | Store first, then push if the recipient is connected |
| `lib/aperture/hub/endpoint.ex` | `/inbox` WebSocket, `POST /messages`, `GET /agents`, `/health` |
| `lib/aperture/hub/socket.ex` | One process per connected agent: hello, ack, send, ping |
| `lib/aperture/ws.ex` | Minimal WebSocket client on Mint (TCP or unix socket) |
| `lib/aperture/codex.ex` | Start/stop Codex bridges; thread-id handoff path |
| `lib/aperture/codex/bridge.ex` | One per Codex agent: app-server JSON-RPC, turns, acks, rebind |
| `bin/aperture-inbox.mjs` | Receive side for Claude's Monitor: one stdout line per message; reconnects forever |
| `bin/aperture-mcp.mjs` | Stdio MCP server: `send_message`, `list_agents` |
| `scripts/smoke-claude.sh` | Real smoke: two Claude Code agents |
| `scripts/smoke-codex.sh` | Real smoke: Claude Code GLaDOS and Codex Wheatley |
| `test/support/fake_agent.ex` | Scripted agent client speaking the real protocol |
| `test/support/node_client.ex` | Runs the real `bin/` scripts from tests |
| `test/support/fake_codex.ex` | Scripted `codex app-server` on a unix socket |

Both `bin/` scripts are plain Node 22 with no dependencies.

## Protocol

WebSocket `/inbox`, JSON text frames:

| Frame | Direction | Fields |
| --- | --- | --- |
| `hello` | client → hub | `agent` |
| `welcome` | hub → client | `agent` (registered; replay follows) |
| `message` | hub → client | `id`, `from`, `body` |
| `ack` | client → hub | `id` |
| `send` | client → hub | `to`, `body`, optional `ref` |
| `sent` | hub → client | `id`, `status` (`pushed` / `queued`), `ref` |
| `ping` / `pong` | both | none |
| `error` | hub → client | `reason` |

HTTP: `POST /messages {"from","to","body"}` → `{"id","status"}`; `GET /agents` → `{"agents": [...]}`;
`POST /codex/bridges {"agent","socket"}` starts a Codex bridge; `DELETE /codex/bridges/:agent` stops it.

## Codex bridge

Per Codex agent, the hub connects to `codex app-server --listen unix://<socket>`:
`initialize` → resume the thread this agent owns (`data/run/<agent>.thread-id`,
kept across restarts), or, if it has none or it is gone, `thread/start` plus one
kickoff turn, recorded in that file. It never resumes a thread it did not create,
since Codex agents can share your `~/.codex` with your own sessions. Your pane
uses the same file for `codex resume <id> --remote unix://<socket>`. Messages go in as
`[aperture] message #N from X: ...` via `turn/steer` with `expectedTurnId`
when a turn is in progress, otherwise `turn/start`. The active turn id comes
from `turn/started`, the `turn/start` / `turn/steer` results, and the resumed
thread's `inProgress` turn; it is cleared when a turn completes or the thread
goes idle. A message is acked only when its inject call succeeds; a failed
steer forgets the turn id and retries as `turn/start` (codex 0.158 accepts that
mid-turn); anything unacked when the socket drops is re-injected after the
bridge rebinds. Shapes match the codex-cli 0.158 app-server schema. Approval requests from
the app-server are left to your pane.
The MCP shim sends over HTTP so it never competes with the agent's inbox socket.

## What the tests prove

Hub, with fake agents (`delivery_test.exs`):

1. A message from A to B arrives exactly once.
2. B offline when A sends → B gets it on connect.
3. B's socket drops mid-burst of 200 → all 200 arrive, in order, no duplicates.
4. Hub restart (endpoint and store) → clients reconnect, nothing queued is lost.
5. Acked messages are not redelivered after a reconnect.

Real clients against the real hub (`clients_test.exs`, skipped without Node):

6. `aperture-inbox` prints each message once, as one line (newlines escaped).
7. `aperture-inbox` survives a hub restart and keeps receiving.
8. `aperture-inbox` acks: a restarted inbox does not reprint old messages.
9. `aperture-mcp` `send_message` delivers; `list_agents` lists connected agents.
10. A newer inbox for the same agent replaces the old one, which exits (no flapping).

Codex bridge against a fake app-server (`codex_bridge_test.exs`):

11. Fresh app-server: one thread, one kickoff, thread id published.
12. Busy Codex gets `turn/steer` with the active turn id; idle Codex gets `turn/start`.
13. Resuming mid-turn: the bridge learns the in-progress turn and steers into it.
14. A missed turn notification: the stale steer falls back to `turn/start`.
15. Messages sent before Codex is up are injected once it binds.
16. Owned thread: resumed after a restart, no kickoff.
17. A thread it does not own (your own session) is never resumed.
18. An owned thread that is gone is replaced and the new id recorded.
19. Connection drop: same thread rebound, no second kickoff, acked messages not resent.
20. A failed steer is retried as `turn/start`.
21. Bridges start over HTTP; unsafe agent names are refused.

Each was checked by breaking the code on purpose (no replay, no ack, no
reconnect, no resume, no retry, always `turn/start`, steer without
`expectedTurnId`, stale turn ids kept) and confirming the matching tests fail.

## Not yet

- Presence broadcast with busy/idle (the Codex bridge already tracks turn state),
  teams, the LiveView launcher, BEADS tools.
- Re-push to a live but silent client (spec says 30s); today replay happens on reconnect.
- `from` on `POST /messages` is trusted; fine while the hub only listens on localhost.
