# hs67j — BEADS timeout recovery (2026-10-10)

## Change / operation
- All hub BEADS calls (HTTP/MCP and TeamTasks polling) use one supervised FIFO queue. External/manual bd processes are outside this queue.
- Hard **45s total call ceiling**, measured before enqueue; normal work deadline is 43s to leave response margin. Queue eligibility is 8s, CLI limit 28s, readback limit 5s. Both TERM/KILL grace periods are reserved from the remaining absolute deadline, including for readback. Limits can only be shortened through application config. If the queue itself stalls, the caller still returns at 45s with an explicit indeterminate/no-retry result for mutations; a stale queued request is rejected before execution.
- Caller-process liveness is not an HTTP disconnect detector (Bandit may remain alive). The absolute deadline/queue age, not that guard, prevents stale writes. No launcher or Codex tool_timeout_sec change.
- MCP fetch **and JSON body consumption** have a hard 48s deadline, below the client's 60s default. For mutations, network loss, malformed/incomplete response or timeout returns explicit indeterminate / may-have-committed / do-not-retry; reads return a no-result error. APERTURE_BEADS_TIMEOUT_MS may shorten but never increase the 48s ceiling (used in real HTTP transport tests). No automatic retry.
- stdout is retained while bd runs; stderr is separate in a temporary private directory. Exit-0 responses still follow existing small-result shaping.
- At deadline: TERM to the actual CLI OS PID, wait 1s; then KILL if still alive, wait 1s. **Not a Dolt restart; does not prove rollback.** Readback starts only after exit is observed. If exit is unconfirmed the queue fails closed until its exit-status arrives.
- A timed-out mutation returns HTTP **409**, `outcome: indeterminate`, `retry_safe: false`, operation, candidate task ID and readback. MCP preserves this detail as an error result. NOT reported as mutation success, even if a row is observed.
- Create: recover ID only from complete JSON stdout. No valid receipt ID means unavailable readback; never search by title or automatically re-create. Other mutations use their validated task ID. Readback is one `show`, never a write/retry. It can fail/timeout; uncertainty remains.
- Readback is a point-in-time observation, not exactly-once proof (especially note appends or concurrent external clients). Inspect it before manual follow-up.
- Callback raises/throws/exits are contained; the queue does not restart. The active Port is registered immediately after spawn and cleared only when its exit-status is consumed. Exceptions preserve it and block subsequent work; no active Port means the queue remains ready. Mutation exceptions are conservatively indeterminate; read exceptions are errors.
- Queue block/unblock transitions emit error-level metadata-only logs. /health is nonblocking (ETS status, not a call queued behind bd) and always returns **200** while the hub is alive. The x-aperture-beads header and response body carry ready/busy/blocked/unavailable; queue readiness must not trigger a second hub via the Dock/launchd smoke checks. Inbox routing remains independent.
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

Review R1/R2 red first: total budget exceeded (2132ms against 800ms configured), callback exception killed queue, inherited-stdout child path lacked blocked/health acceptance. Two real MCP HTTP tests also failed: partial JSON body stall and connection loss. Added green checks exercise total queue+CLI+recovery bound, deadlined queued writes never executing later, malformed CLI JSON shape containment, callback exception with a live tracked Port, inherited-stdout child block/recovery, health state transitions and payload-free transition logs. The MCP tests cover the body deadline as well as headers and assert exactly one request.

C1 red first: blocked-queue liveness test expected 200 but received 503. Corrected /health to always 200, retaining the bd state in header/body; ready and blocked transitions are asserted. Dock, launchd runbook and smoke scripts were inspected: their curl -f status check must not be used as a bd readiness gate.

Commands:
- APERTURE_TEST_PORT=4698 mix test test/aperture/beads_recovery_test.exs test/aperture/beads_test.exs
- APERTURE_TEST_PORT=4698 mix test
- mix format --check-formatted (changed Elixir files); git diff --check.

Results after R1/R2: **20/20 BEADS tests pass** (including two real MCP transport cases inside the suite); full suite **116/117 pass**. The sole failure remains the baseline exception below. Formatting, JS syntax checks and git diff whitespace checks pass.

Full-suite exception: unchanged teams_test.exs:182 expects bypass on the remote Codex resume TUI. Launcher intentionally omits it (uguou fix). Same failure reproduced in detached baseline **d94b031** worktree with mix test test/aperture/teams_test.exs:113. Not fixed in this task.

## Rollout gate
**Reviewed and deployed in the authorized window below.** Future restarts still require coordination.
After merge + agreed window: verify main SHA, compile there, confirm no in-flight bd operation, restart only com.aperture.server; check /health with **x-aperture-beads: ready**, inbox reconnection and read-only task list/show. No throwaway live task required.
Existing MCP processes loaded the old script: normal MCP reconnect/restart is needed for structured 409 details **and the 48s transport fallback**. Until then a hub 409 still gives the explicit indeterminate warning (without readback), but connection loss still uses the old generic transport error. Do not claim the new transport guard live before reconnect.
After deploy, record issues.jsonl mtime, perform one read-only list/show, compare mtime and inspect metadata-only queue/command logs. An unchanged mtime alone is not proof an export would otherwise have run (throttle/hash conditions may suppress it).

### Child/server work and blocked-state recovery
Only the direct bd PID is signaled, not an entire process group. A git/dolt child inheriting stdout can outlive that PID and retain the pipe: the queue stays blocked until EOF/exit-status arrives. A child with detached/closed stdout can also outlive it; exit confirmation is not proof of quiescence of all descendants. Dolt sql-server is separately launchd-managed and is never signaled by this code. Server-side SQL/commit/push can finish after the client exits; readback can therefore show an older state temporarily. **After indeterminate, wait and show/list again before deciding any manual retry.**

If /health reports blocked, inspect the CLI/children and logs read-only; do not automatically restart the hub to clear it. A hard BEAM/queue kill cannot preserve its in-memory Port ledger. Any coordinated restart requires confirming old CLI/children are no longer active (or a separate operator decision), otherwise it can erase the fail-closed protection. No new process-tree termination permission is implied.

No Dolt restart, compaction, purge, credential access or global bd setting change. Rollback = reviewed code revert + coordinated hub/MCP restart; no DB schema/config rollback needed.

## Live acceptance — 2026-10-10 23:12 UTC
- GLaDOS authorized window #1952; main clean at d540181c1fa65b2198f50474a9e02ab558b1eab4. Compile succeeded (existing unused Logger warning only); no bd CLI active before switch.
- Only com.aperture.server restarted, once, 23:12:35–36Z. launchd PID 40529 → 93841. No agent/MCP/Dolt restart.
- /health 200, x-aperture-beads: ready, body `ok; bd queue ready`.
- list_agents: glados, peppy, wheatley. Both peers confirmed inbox receipts (#1956, #1957); Peppy remained connected.
- Actual list_tasks + show_task(hs67j) succeeded. CLI timings 318ms / 81ms; queue wait 0ms each.
- issues.jsonl before/after read pair: mtime_ns 1791673910124030002 and size 18593349, unchanged. This observation alone does not prove the export would otherwise have been due.
- Four new bd log lines matched metadata-only allowlist; zero unexpected bd payload lines. No task content/credentials printed by new logging.
- Existing MCP processes were NOT restarted: structured 409/48s transport fallback requires their later normal reconnect. Hub deadline/queue/export changes are live now.
- visually verified: no (no UI change; acceptance exercised real HTTP, BEADS subprocesses and inbox reconnection).
