# hs67j — BEADS timeout recovery (2026-10-10)

## Change / operation
- All hub BEADS calls (HTTP/MCP and TeamTasks polling) use one supervised FIFO queue. External/manual bd processes are outside this queue.
- Queue wait limit: 30s. Expired queued calls or dead callers never start their command. The running CLI has a separate 30s limit. Both limits have application config overrides for tests.
- stdout is retained while bd runs; stderr is separate in a temporary private directory. Exit-0 responses still follow existing small-result shaping.
- At deadline: TERM to the actual CLI OS PID, wait 1s; then KILL if still alive, wait 1s. **Not a Dolt restart; does not prove rollback.** Readback starts only after exit is observed. If exit is unconfirmed the queue fails closed until its exit-status arrives.
- A timed-out mutation returns HTTP **409**, `outcome: indeterminate`, `retry_safe: false`, operation, candidate task ID and readback. MCP preserves this detail as an error result. NOT reported as mutation success, even if a row is observed.
- Create: recover ID only from complete JSON stdout. No valid receipt ID means unavailable readback; never search by title or automatically re-create. Other mutations use their validated task ID. Readback is one `show`, never a write/retry. It can fail/timeout; uncertainty remains.
- Readback is a point-in-time observation, not exactly-once proof (especially note appends or concurrent external clients). Inspect it before manual follow-up.
- Added logs: operation, OS PID, command duration/exit outcome, queue duration and recovery duration/status. No argv, IDs/titles, notes, stdout/stderr or credentials. TeamTasks no longer logs raw bd error payloads.
- Existing nonzero-exit/invalid-JSON behavior is unchanged; this addresses timeouts, not every possible indeterminate CLI failure.

## Setting: approved before implementation
GLaDOS #1937 approved **BD_EXPORT_AUTO=false only for list/ready/show subprocesses**, including recovery/TeamTasks. No global config file/database setting change. Mutation subprocesses inherit existing export configuration; backup configuration untouched.

Verified upstream bd **v1.0.2**:
- [internal/config/config.go](https://github.com/steveyegge/beads/blob/v1.0.2/internal/config/config.go): export.auto defaults true; Viper prefix BD, dots/hyphens become underscores, env overrides config.
- [cmd/bd/export_auto.go](https://github.com/steveyegge/beads/blob/v1.0.2/cmd/bd/export_auto.go): maybeAutoExport checks export.auto; no read-command guard.
- [cmd/bd/main.go](https://github.com/steveyegge/beads/blob/v1.0.2/cmd/bd/main.go): post-run invokes backup/export.

Avoids read-triggered full JSONL exports; does not claim to eliminate all Dolt latency or disable read-triggered backups.

## Verification
Red first: 4 new real-subprocess tests failed on unchanged hub: persisted write + JSON then slow exit; no create receipt; append-note once; concurrent calls/TeamTasks.
Tests use an isolated temporary fake database, never the real task database. The delayed CLI execs the actual Node binary, not the Volta shim, to test the same direct-PID lifecycle as the installed native bd binary.

Added coverage: timeout/readback/no duplicate create; no receipt/no title search; no duplicate appended note; failed readback remains indeterminate; read timeout; queue expiry never executes; serialization including TeamTasks; HTTP + real MCP preserves recovery detail; TERM-resistant CLI killed/reaped before readback/next call (PID verified absent).

Commands:
- APERTURE_TEST_PORT=4698 mix test test/aperture/beads_recovery_test.exs test/aperture/beads_test.exs
- APERTURE_TEST_PORT=4698 mix test
- mix format --check-formatted (changed Elixir files); git diff --check.

Results: **14/14 BEADS tests pass**; full suite **110/111 pass**. Formatting, JS syntax checks and git diff whitespace checks pass.

Full-suite exception: unchanged teams_test.exs:182 expects bypass on the remote Codex resume TUI. Launcher intentionally omits it (uguou fix). Same failure reproduced in detached baseline **d94b031** worktree with mix test test/aperture/teams_test.exs:113. Not fixed in this task.

## Rollout gate
**Not installed / hub not restarted.** Review local branch first.
After merge + agreed window: verify main SHA, compile there, confirm no in-flight bd operation, restart only com.aperture.server; check /health, inbox reconnection and read-only task list/show. No throwaway live task required.
Existing MCP processes loaded the old script: normal MCP reconnect/restart is needed to expose structured 409 details. Until then they still see the explicit indeterminate warning, but not the readback object.
No Dolt restart, compaction, purge, credential access or global bd setting change. Rollback = reviewed code revert + coordinated hub/MCP restart; no DB schema/config rollback needed.
