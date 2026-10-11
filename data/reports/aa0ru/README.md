# Aperture v4 — live hub latency

Task aperture-aa0ru; GLaDOS #2256. Measured 2026-10-11, 22:56:56–22:59:39 UTC. **Absolute v4 numbers only; no v3 baseline exists.**

## Public quote (two lines)

> On a local Apple M3, Aperture v4 delivered 200 synthetic messages from its real MCP tool to the recipient WebSocket inbox at a median of 4.67 ms (p95 7.14 ms; p99 23.13 ms).
> This measures the local hub transport, including durable message storage—not an AI reply; the live agents remained connected, with no hub restart.

## Results

All values in milliseconds. Nearest-rank percentiles: sorted sample at ceil(n × p). Raw samples, warmups and phase timestamps are in results.json.

| Operation / boundary | n | p50 | p95 | p99 | max |
|---|---:|---:|---:|---:|---:|
| HTTP send → inbox, 1 subscriber | 200 | 5.69 | 7.53 | 11.30 | 12.51 |
| HTTP send response (1 subscriber) | 200 | 6.52 | 8.68 | 12.13 | 13.43 |
| MCP send → inbox, 1 subscriber | 200 | 4.67 | 7.14 | 23.13 | 25.62 |
| MCP send response (1 subscriber) | 200 | 6.36 | 9.42 | 23.45 | 28.52 |
| MCP send → inbox, 4 connected subscribers | 200 | 4.57 | 6.41 | 7.44 | 10.29 |
| MCP send response (4 subscribers) | 200 | 6.20 | 8.35 | 9.73 | 13.06 |
| HTTP list_agents round-trip | 200 | 3.10 | 4.26 | 5.97 | 7.25 |
| MCP list_agents round-trip | 200 | 3.63 | 5.12 | 6.51 | 28.98 |
| HTTP list_tasks round-trip | 50 | 166.72 | 209.05 | 232.11 | 232.11 |
| MCP list_tasks round-trip | 50 | 167.29 | 216.22 | 246.35 | 246.35 |

**The list_tasks p99 is the maximum of only 50 samples**, not a reliable estimate of a long-run tail. The message p99 is also only an empirical 200-sample quantile; no confidence interval or service-level claim.

## Method and boundaries

- Native Node v24.15.0, built-in fetch/WebSocket/child_process only; no dependencies or tools installed. Scratch script: /tmp/aperture-aa0ru/measure.mjs; SHA256 4ee4199992385c207dc2fe67dc788a3ad8d3d7156f3332f3ab9e2627936326ad. Script remains in scratch, not installed in the repo.
- Apple M3, 8 logical CPUs, 16 GiB RAM, arm64 macOS. Real local hub http://127.0.0.1:4518; production-like everyday live hub, not an isolated or saturation benchmark. LaunchAgent MIX_ENV=dev. BEAM executable is Erlang 29.1.1_2. Other local/agent activity was not stopped or controlled.
- On-disk source reference 4f3dca623ba9f29b20af93d5cf268f28242acd74. MCP file SHA256 33208a9b49750ad7e34b875b6e52b8907fb67b47044357fb94f7dd2e54977dcb. The running hub was not recompiled/restarted; its PID93841 and start time stayed unchanged. Endpoint source matches the deployed hs67j d540181 revision. Do not interpret the current checkout SHA as a freshly deployed binary version.
- MCP path uses the actual bin/aperture-mcp.mjs subprocess, initialized once over stdio JSON-RPC. Timing starts before the parent writes tools/call. Process startup/initialization is excluded. HTTP path starts before fetch. One persistent client; response timing includes reading the full response body.
- Message timing ends on entry to the synthetic recipient WebSocket onmessage handler, correlated by a unique 128-byte ASCII message body. One process monotonic performance.now clock at both boundaries. WS uses hello/message/ack as in bin/aperture-inbox.mjs, without running a model, Monitor tool, Codex bridge or real agent.
- Router stores the message through the real SQLite Store before pushing it. ACK is sent after receipt and excluded from the latency endpoint; final read-only SQLite verification found every synthetic row acked. No mock database or mocked network boundary.
- Three sequential message phases, each 20 warmups +200 measured messages at a maximum aggregate 10/s. First HTTP→one inbox, then MCP→one, then MCP→four distinct connected inboxes, sequential round-robin (50 measured messages per subscriber). Four connections are concurrent; **requests are not**. This is not fan-out, throughput capacity or a four-way parallel stress test.
- list_agents: 5 warmups +200 measured per HTTP/MCP path, ≤10/s. list_tasks: 5 warmups +50 per path, ≤2/s, one outstanding call, filter status=open/limit=20. Uses real hub→serialized bd subprocess after the hs67j fix. Task bodies are not in the artifact.
- Phases ran serially, not randomized. The lower four-inbox p99 does not prove that extra subscribers improve latency; ordinary scheduler/cache/time variation can explain it.
- Safety: unique synthetic sender/recipient names checked against existing connections; never register as a real agent. Periodic health/BEADS checks; bounded client timeouts; stop on errors or slow calls. No saturation, agent restart, hub config change, DB deletion, credential access or external request.

## Integrity and cleanup

- 600 measured +60 warmup messages =660 total, **660 received, 660 acked**, no missing/duplicate delivery or call error observed. Synthetic messages are retained for evidence; no deletion. Parent closes its own sockets and MCP stdin.
- Initial/final real connected set: glados, peppy, wheatley. No synthetic recipients remain connected. This proves endpoint presence at the boundaries, not a continuous model responsiveness measurement.
- /health HTTP200, x-aperture-beads=ready before/after. One external passive observation during list_tasks saw busy, expected while bd runs; no blocked state or error. Hub PID93841 unchanged; no restart.
- issues.jsonl mtime unchanged across the measured run, consistent with reads not triggering auto-export.
- No screenshots, message bodies from real agents, task content, secrets or credentials in these artifacts.
