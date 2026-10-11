# PR #1074 — aperture-na3o8

2026-10-11 UTC. Operator approval relayed by GLaDOS #2071/#2107.

- Read the full application diff and independent APPROVE addendum. Original head conflicted after #1073; stopped for the application owner. Authorized replacement b5ecb09d12d1d3d5f78bcd2d6436c2c4e60cc28a: normal merge, test conflict preserves both behaviours, CI 5/5 green.
- Ready → existing auto-merge workflow 38155295719 → main **748f6b728946efa3af7d067e5f3eb8f081984066**, merged 16:24:33Z.
- Build queued 16:24:35.690Z; Dokploy **flSBM2Ops2lFeErTqd3wp** done 16:33:34.073Z. Live checkout matches merge SHA; runtime image IDs match build log.
- Hono, Financeiro, GP, Secretaria recreated after merge, running, restarts 0 / OOM false. Docker health is null (no HEALTHCHECK), not a claimed Docker healthy state. Migrator exited 0, applied 0 / failed 0 (no migration).
- TLS HTTP 200: app /auth, Financeiro /reembolsos, GP and Secretaria /solicitacoes-fco, KR Digital /login.
- **visually verified: yes**. Existing Financeiro session → Reembolsos → Avisar Vidal preview: two ZIPs, estimated 1.8 MB of 9.0 MB; photos 4.8 MB → 1.3 MB; original-preservation notice and single-email-fit message rendered correctly. This sample needs only one email, so it does not exercise a multi-email split.
- Clicked **Cancelar**, verified dialog gone. Never clicked Confirmar envio, never invoked a send. Preview may persist its authorized prepared row; it is not read-only.
- Hono memory: 36 samples from 16:35:38 to 16:38:16Z, spanning preview: **103.2–117.2 MiB / 1 GiB**. Later 115.6 MiB, running, OOM false, restarts 0. Raw resource-only samples in hono-memory.txt. No PII screenshots persisted.
