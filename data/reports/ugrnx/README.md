# @hermes diagnostics/PDF rollout — aperture-ugrnx

Approved source7295b4144121e527f68af976553f1de785c21087; GLaDOS2082/standing operator approval. Installed2026-10-11, during #1074 conflict hold. Runtime diff6 modules and runbook read.

- Actual gateway binary `/opt/homebrew/opt/node/bin/node` v25.9.0; OpenClaw2026.6.34; host-bundled clawpdf0.3.0 public ESM export verified. No installation/dependency changes.
- Isolated temporary source/tests on Mini:178/178 PASS,0failed/cancelled/skipped,10522.8ms. Temporary tree removed after collecting metadata-only probes.
- OFF/quiesce:23done+2failed claims,0effects,integrityok,no listener. Config parsed equality: only enabled changed. No state/ledger resets.
- Protected backups (Mini,0600):
  - ~/.openclaw/openclaw.json.pre-ugrnx-on-20261011-160620Z
  - ~/.openclaw/openclaw.json.pre-ugrnx-off-20261011-160642Z
  - ~/openclaw-migration-backups/hermes-ugrnx-src-20261011-160642Z.tgz (27481B)
  - ~/openclaw-migration-backups/hermes-ugrnx-state-20261011-160642Z.tgz (4191B)
- Old five affected files hash-match v1.3 4727285; source archive retains full rollback tree. Copied only six approved files incl context-diagnostics.mjs; all hashes match (source-hashes.json). No env/config schema/WAHA/Node changes.
- OFF probes all pass first attempt, harness openclaw: tool8285ms/admitted1/after1/full context; none2812ms/admitted0; abort6050ms/settled2049ms after abort/inflight0. Exact tools.effective PRIVATE25 / public-probe1. Probe transcripts removed using bounded session-id rule, no contents read. No codex-home.
- ON readback:2026-10-11T16:09:27.015Z started enabled:true; launchd running pid90782; zero SERVICE_DOWN since startup. Config equality proves only switch changed.
- No WhatsApp messages sent. No live PDF/user-content smoke: visually_verified:false, vision_verified:false. Infrastructure acceptance is actual-runtime tests + real gateway probes, not a claim of live vision quality.

Rollback: OFF/quiesce, restore the five v1.3 files from protected source archive (new unused diagnostics module may be removed in approved rollback), probes, ON; preserve state/ledger.
