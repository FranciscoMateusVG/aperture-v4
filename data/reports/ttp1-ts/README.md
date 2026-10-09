# TTP task 1 — TS preflight (not a completed trial)

Preflight checked 2026-10-09 14:47:54Z. T0/T1 are not yet assigned; GLaDOS sends TTP_START.
Baseline portal-ts `4eb141d7d9a5bfac57c4972480a4b5bec8bcd4dd`, push run37937423977 successful. Fresh real HTTPS baseline login, v1 HTML/API list and logout pass (baseline-smoke.json). This is NOT a claim that the unimplemented v2 feature passes.

## Logical starting state

Fake `74e677c764a0dc11d3ec6ce61e62f10df417a2c2`, freeze `270224676d61431c2d26a8e20ec911c328a1f5f3`. Source git branch staging/ttp-fake-v2, autoDeploy=false, image and limits in preflight.json. No fake source change, portal redeploy or production change.

Reset scenario cancel, start, admin checkpoint cancel: current LOT-0003 open with IMP-0001/IMP-0002; residual general instructions/file and previouslyCancelledIn=LOT-0001; earlier cancelled LOT-0001 in history. Exact open DTO equals frozen rebatchedBatch. Four downloads match frozen PDF bytes/length/MIME/SHA256. Manifest unchanged by RO probes.

Same logical scenario/checkpoint/DTO/PDF/clock/bundle will be used for Rust/Phoenix. Generation increments by design and seed_sha256 includes it; archive both per trial (GLaDOS #1573). Frozen initial IDs/hashes used by smoke do NOT depend on generation. New upload/document IDs do, but this home/download smoke does not use them or derive expectations from app output.

## Admission / reproducibility

Both repo variables were changed together before T0: TTP_FAKE_SHA to the v2 SHA and TTP_SMOKE_CONFIG to archived smoke-config.json. Readback matches. Canonical config SHA256 `6353182b592e7670e6c9e575c88a47e705a62d89e365ac03820ff73dfae554c1` (sorted JSON, no final newline). Raw admin manifest SHA256 `f75e7ae9881edb3f637684ad56d7cc86f4b72833521772336b1471c556b86c5e`. Compare pipeline snapshot hash with this archive at acceptance. Old vars archived for restoration (selector absent, fake v1 SHA).

Cache profile **baseline-warm** for all three: existing baseline outputs/layers permitted, PR/push stores isolated, no prior task1 outputs; actual hit/miss recorded. No cold/warm pooling. Single frame runner + serial protocol; frame and both Incluir runners online/idle, no active/queued runs at readback. Incluir priority: preserve any contaminated trial and report interference, never silently discard code failures.

Exact workflow, locks, smoke and spec hashes recorded in preflight.json. Configuration and state are synthetic/non-secret. visually_verified:false; HTTP proof only, visual acceptance separate. No TTP result/duration claimed yet.

## Completed TS trial

T0 `2026-10-09T14:48:41.788Z` (#1580) → T1 `2026-10-09T15:24:13.730151Z` (`smoke.completed_at`): **2131.942s (35m31.942s)**. PR#23 head884e977 approved after one CHANGES review; squash merge `8ab20741e8bfec807cec4b5d844edca94040d322`. Three PR CI attempts and pushrun37951288414 attempt1 archived, all green; deploy skipped on PR by design. No attempt dropped.

Live `/version` exact merge, health200, Dokploy done and container running; authenticated v2 home LOT-0003, four downloads with exact frozen hashes, action marker and logout pass. Config snapshot matches independent preflight archive; fake manifest/boot/gen unchanged. No fake reset/variable advance.

Merge→smoke 89.730s; stages 36.910s, unattributed0. Full stage/bucket table in summary.json. API timestamps second precision. Cache profile baseline-warm, hittrue; no measured external contention. CI image and rebuilt Dokploy image IDs recorded separately.

Infra visual check not performed; operator/reviewer visual acceptance remains separate. Usage counters unavailable to infra (null, not0). Runtime/source secrets and raw agent transcripts not archived.
