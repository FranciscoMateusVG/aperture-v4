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
