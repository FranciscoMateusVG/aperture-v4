# Hermes v1.1 corrected rollout — t23ld

Approved source: 945677609f0f88fb4682bdd77508c89f1d0ff5a2.
Started only after Phoenix T1 2026-10-09T18:02:51.694425Z.
Source re-review: review-hermes-wa-6618075.md Addendum 3 PASS.

## Gates collected

- Actual Mini gateway Node v25.9.0, isolated exact-source tests against installed OpenClaw 2026.6.34: **160/160 pass**, 0 fail/cancel/skip, 4106.417959 ms; exit 0. Explicit TAP reporter rerun because initial default reporter omitted the count (initial exit was also 0).
- OFF-first surgical toggle; parsed before/after config proves only enabled true→false.
- Graceful daemon stop. SQLite readonly integrity ok; 8 done + 2 failed claims, 0 effects, no open state handles, no gateway listener.
- Private backup paths (Mini, modes 0600):
  - ~/.openclaw/openclaw.json.pre-t23ld-on-20261009-180737Z
  - ~/.openclaw/openclaw.json.pre-t23ld-off-20261009-180756Z
  - ~/openclaw-migration-backups/hermes-t23ld-src-20261009-180756Z.tgz (20701 bytes)
  - ~/openclaw-migration-backups/hermes-t23ld-state-20261009-180756Z.tgz (2261 bytes)
- Installed exact approved modules and transform; all 12 source file hashes verified. Plugin file itself is unchanged from initial v1.1, so its hash alone is not evidence of the corrected context/gate modules; full set verified.
- Gateway restarted OFF. No package install, .env/Node/WAHA configuration changes or state resets.

Rollout still in progress. Do not claim live history/private/vision acceptance from unit tests or model-free probes.

## OFF probes and G-src

- Loaded plugin path confirmed; actual harness pin predicate true for both agents.
- tool: pass:true, openclaw, 6073 ms, before/admitted/after=1, blocked=0, all 10 hook context fields, inflight=0.
- none: pass:true, openclaw, 3345 ms, no hooks/tools, inflight=0.
- abort: **pass:false**, failures=[no_tool_call], openclaw, settled 4141 ms / 140 ms after abort, inflight=0. Known model-timing flake; NOT represented as a pass. Task explicitly permits the known flake; GLaDOS #1737 explicitly approved ON after these results.
- Separate keep-probe inventory: tools.effective equals PRIVATE 25 / PUBLIC 1 exactly. Probe transcript files removed by the plugin's own bounded session-id filename rule without reading contents. No codex-home.
- G-src: one authorized synthetic self-chat send, fixed neutral text. Unique recent history match has **source=api**, not app. Initial full-ID equality failed; no false source claim was based on a non-match.
- GLaDOS #1742 authorized exactly one additional synthetic send to capture shapes in the same process. HTTP 201: sender chooses **response.key.id**; string, one bare stanza, 22 uppercase hex characters. History: string **true_OWNER_CUS_STANZA**, three segments, stanza 22 uppercase hex characters, source=api; no extra parts. Full-string equality false. Cross-segment stanza equality was not captured, so is NOT asserted.
- Shape evidence sent to Wheatley #1745 for a separate code fix. No IDs, message contents, credentials or sent-ledger digests retained in this report.
- Synthetic API messages are not forged into the Hermes sent ledger or removed from history. They correctly contaminate the last-10 window until they age out. This was disclosed to GLaDOS before the PRIVATE follow-up smoke.

## Activation

GLaDOS #1737/#1742: finish and switch ON, without waiting for the separate ledger fix.
Existing surgical script dry-run and apply exit 0; config comparison confirms only enabled false→true. Gateway restart exit 0; checked ON 2026-10-09T18:11:31.486198Z.

Pending: supervised group-history question and PRIVATE ask → actual registered answer → follow-up PRIVATE with omission/digest-hit proof. The send/history shape mismatch is a known remaining risk; installation/ON is not full functional acceptance. vision_verified:false, visually_verified:false.

Final gateway readback: started enabled:true at **2026-10-09T18:11:31.928Z**, plugin loaded, Slack configured/running; zero SERVICE_DOWN since this startup, no codex-home. Readback completed 18:11:51.796851Z. Config reload caused an earlier ON start at 18:11:14.946Z before the explicit restart; the final fresh process is the 18:11:31.928Z one.

## Canonical receipt update — authorization #1751

New approved SHA **662d6bbcc8a4b3cb268b8bb05cb747a3c9e7f4c5**, Addendum 4 PASS. Read the complete context/service delta: raw receipts are bound only at successful send to the code-owned self-chat destination; lookup never borrows a raw stanza. Existing raw rows are not backfilled.

- Exact-source isolated suite on actual gateway Node v25.9.0: **164/164 pass**, 0 fail/cancel/skip, 4005.3785 ms, exit 0.
- OFF/quiescent; state integrity ok, 8 done + 2 failed claims, 0 effects/active claims/open handles; no gateway listener.
- Fresh protected Mini backups, mode 0600:
  - ~/.openclaw/openclaw.json.pre-t23ld-662-on-20261009-181927Z
  - ~/.openclaw/openclaw.json.pre-t23ld-662-off-20261009-181931Z
  - ~/openclaw-migration-backups/hermes-t23ld-662-src-20261009-181931Z.tgz (28511 bytes)
  - ~/openclaw-migration-backups/hermes-t23ld-662-state-20261009-181931Z.tgz (2261 bytes)
- All 12 deployed modules hash-matched approved source; transform installed, restarted OFF.
  - context.mjs SHA256: 69d69a808d2e73b30d4b243643d6b0e7bf82768a7804d4bf4959789d4560e57c
  - service.mjs SHA256: 210b2dda620788c9f25915ca55dccf4486214c5257ce14864d1d11826222e700
- Prior live G-src source=api evidence reused; no third synthetic message sent.
- Previous synthetic API messages AND old raw-receipt replies must leave the last-ten window before the private follow-up smoke. No ledger backfill or history deletion.

662d6bb OFF probes: tool pass:true (6821 ms; admitted/after=1, full context); none pass:true (3909 ms); both openclaw. Exact inventories 25/1; probe transcripts cleaned. Abort remains pass:false/no_tool_call, but settles 138 ms after cancellation with inflight=0 (known flake authorized in #1751). Metadata-only evidence: probes-662d6bb.json.

**662d6bb ON at 2026-10-09T18:21:02.465Z**: plugin loaded, Slack configured/running, no SERVICE_DOWN since final startup, no codex-home; activation-662d6bb.json. Supervised live canonical-equality/PRIVATE follow-up gate remains pending. GLaDOS notified; no inferred live acceptance.

## Supervised attempt — NOT accepted (GLaDOS #1757)

Read-only log check after 662d6bb ON:
- 18:24:19.553Z: done, kind=dm, reason=ok.
- 18:24:19.557Z: job profile=PUBLIC, outcome=ok, 6913ms.
- 18:25:04.915Z: drop reason=stale. No second PRIVATE job in this interval.

Read-only GET of the latest 10 self-chat messages + SQLite query-only/HMAC lookup at 18:30:16.790Z:
- The new API reply timestamped 18:24:18Z has exact AND canonical sent-ledger hit, recorded after this deploy. This proves the new canonical receipt lookup against actual history, but not PRIVATE routing of a follow-up.
- Two entries matching the authorized neutral synthetic text (timestamps 18:09:25Z and 18:11:04Z) remain in the last 10. They now report **source=app**, whereas the unique recent matches immediately after each send reported **source=api**. Raw IDs were not retained to compare across these snapshots; identification uses the neutral text and send-time window. This is a serious provenance-stability anomaly, not a proven safe G-src.
- No IDs, HMAC digests, keys, body contents or credentials retained. Metadata-only readback in live-smoke-readback-1.json.
- Reported immediately to GLaDOS #1759 and Wheatley #1760; requested authorization to switch OFF. No remedial mutation performed pending authorization.
- Task remains OPEN/in_progress; no claim of successful PRIVATE follow-up.

## Failed / rollback authorized #1762

v1.1 stopped immediately; protected config backup:
~/.openclaw/openclaw.json.pre-t23ld-rollback-20261009-183107Z.
Quiescent state: 9 done / 2 failed claims, zero effects/open handles.
Rejected source preserved at:
~/openclaw-migration-backups/hermes-t23ld-rejected-662-20261009-183107Z.

Restored **c4c5e41b9c843d6d99bc8ee777c72e424453afc9**, all 9 file hashes exact. Config structurally equal to the previous v1 OFF snapshot, no unrelated changes. HMAC state/ledger kept intact. Gateway started OFF for probes; then ON is explicitly authorized. Task remains failed/rolled back and OPEN, not accepted or closed.

Rollback OFF probes **all pass:true**: tool 6778ms (full context, admitted/after=1); none 3106ms; abort 6071ms, settled 2069ms after abort, admitted/after=1 and inflight=0. Harness openclaw throughout. This rollback's abort truly passed (unlike prior flake). Evidence rollback-probes-c4c5e41.json.

**Rollback complete: v1 c4c5e41 ON at 2026-10-09T18:32:38.056Z**, verified 18:32:45.663657Z. Plugin loaded; Slack configured/running; zero SERVICE_DOWN since final startup; no codex-home. See rollback-on-c4c5e41.json. No WAHA session/webhook, .env, Node, history or ledger changes. v1.1 remains FAILED/ROLLED BACK; task intentionally open per #1762.

## v1.2 replacement — authorization #1780

Approved source **6f32350bfddcebce104632ea5cfa9b4e529b99e7**, review-hermes-wa-7c99ca3.md Addendum 1 PASS plus GLaDOS's read of the final catch→PUBLIC hardening. Full runtime delta read before deployment.

Design supersedes the failed v1.1 acceptance: self-chat plain @hermes = PRIVATE trigger-only, zero history/quote; explicit @hermes contexto = PUBLIC with last 10; forwarded/unverified trigger = PUBLIC trigger-only. Groups keep history. No synthetic WAHA send or source-provenance gate: G-src does not authorize PRIVATE history anymore.

Actual gateway Node25.9.0, isolated exact-source suite: **181/181 pass**, zero fail/cancel/skip; 4029.557208ms, exit0.
OFF/quiescent: 9 done/2 failed claims, zero effects/open handles, integrity ok, listener stopped.
Fresh protected Mini backups:
- ~/.openclaw/openclaw.json.pre-t23ld-v12-on-20261009-184359Z
- ~/.openclaw/openclaw.json.pre-t23ld-v12-off-20261009-184404Z
- ~/openclaw-migration-backups/hermes-t23ld-v12-src-20261009-184404Z.tgz (20519 bytes; rollback c4c5e41)
- ~/openclaw-migration-backups/hermes-t23ld-v12-state-20261009-184404Z.tgz (2368 bytes)
All backup files mode0600. Exact 12 deployed source hashes verified, transform installed, gateway restarted OFF. No history/ledger reset, package install, .env/Node/WAHA change.

v1.2 OFF probes:
- harness pin true; tool pass:true, 6790ms, before/admitted/after=1, full context; none pass:true,3965ms, no tool hooks.
- tools.effective exact PRIVATE25 / PUBLIC1; probe transcript files cleaned with bounded session-id filename rule; no codex-home.
- First abort: pass:false/no_tool_call, inflight0, settledAfterAbort146ms. Unchanged retry: **pass:true**, admitted/after=1, inflight0, settled6062ms /2062ms after abort. Both results preserved; no hidden retry.
- GLaDOS #1783 establishes standing exception only if unchanged repeat again returns no_tool_call with inflight0; no need for it this time because retry passed.

## Final delivered state — v1.2 ON

**6f32350bfddcebce104632ea5cfa9b4e529b99e7 ON at 2026-10-09T18:45:59.633Z**, checked18:46:07.179911Z. Plugin loaded, Slack configured/running, zero SERVICE_DOWN since final start, no codex-home. Surgical config comparison: only enabled false→true. Evidence activation-6f32350.json.

Closed per GLaDOS #1780 after the revised acceptance gates. Earlier v1.1 failures and rollback are preserved as history, not silently reclassified as successes. No new synthetic WAHA message; production live multimodal/visual acceptance not performed in this rollout: **vision_verified:false; visually_verified:false**. The actual-host181 tests and real gateway probes are the verified boundary. Rollback c4c5e41 source/config/state backups remain protected.
