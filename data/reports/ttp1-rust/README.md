# TTP task 1 — Rust preflight (not a completed trial)

Preflight 2026-10-09T15:27:55.740321Z, before T0. Baseline `ac6560f5d715fe98c4d64ca6d9dbe983f8c488e8`, existing push37937762498 green. Fresh authenticated HTTPS smoke explicitly **mode=v1** passes version/health/login/orders HTML+API/frozen v1 ID/logout. The live repo selector does not drive this baseline check.

Explicit v2 negative control against the unchanged baseline: home returns303 (old redirect), smoke fails cleanly with `http_status_303`, logout succeeds. This is expected missing feature, not a trial CI failure and not claimed v2 acceptance. No deployment or source change performed by this preflight.

TS trial finished only after T1 evidence archived. Then reset scenario cancel, start, checkpoint cancel. New generation5; same boot, DTOs/history/four PDF hashes as TS, verified via real private HTTP. Open LOT-0003 with two items, residual general instructions/file and previouslyCancelledIn, cancelled LOT-0001 history. Same fake SHA74e677c/image/clock/bundle. New per-generation seed c426c31552a4641492247605b6e46681fc8e7a00694720a8170f71fb9fd9bb8a. Initial smoke IDs/hashes are generation-independent; new-upload IDs are outside this home smoke.

TTP_FAKE_SHA remains74e677c; TTP_SMOKE_CONFIG switched to archived ttp1-rust config and readback-equal. Canonical config hash **f10a11fc4f913e67139e3b3aa2eff9db8700d3f0facaf8c43090f67a2d2de97e**. Raw admin manifest hash **6833739a6a762a5afb77c85a7d09cd8083938f96ecce5bd5d483917385facabd**. Previous vars and previous finished fake state archived.

Same `baseline-warm` policy as TS; source/lock/workflow/spec hashes recorded. Frame and both Incluir runners online/idle, no active/queued jobs at readback. T0/T1 null until GLaDOS TTP_START and accepted smoke. Prod untouched. visually_verified:false; HTTP-only, visual acceptance separate.

## Completed observed Rust trial — accepted with contention caveat

T0 `2026-10-09T15:28:57.627Z` → T1 `2026-10-09T16:13:04.785334Z`: **2647.158334s (44m07.158s)**. PR#24 approved at03b3b3c, merge922b4bf5, push37956949913 all7stages success; /version exact, health200, real login/v2home/downloads/actions/logout. Manifest/config unchanged. One PRattempt+push archived, no fix round or attempt dropped. Merge→smoke267.785334s; unattributed0.

**NOT strictly isolated:** Incluir scheduledE2E37954659874 on runner2 overlaps PRCI. Four measured stages total26.677s: install0.525s, lint3.614s, compile1.871s, tests20.667s. These are entire stage times overlapping CPU contention, not queue delay or measured slowdown. Reported as conservative direct-stage impact ceiling only; no subtraction or causal claim. Operator#1636 explicitly accepts observed trial with this note and forbids rerun (supersedes initial protocol invalidation). Raw evidence retained.

Detector bug proven by native runner launch path bin.2.337.0 vs regex literal bin; source unchanged during campaign. Authoritative check uses GitHub jobs timestamps. Hermes activation administrative window retained in elapsedTTP but outside frame CI.

See summary.json, contamination.json, detector-diagnosis.json and ci/. visually_verified:false; visual/usage counters separate.
