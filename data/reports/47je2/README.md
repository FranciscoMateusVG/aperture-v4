# Incluir #1078 — aperture-47je2 (2026-10-11)

- Approved final head bb25356d1753c154c0144178974d64e388013f60 (normal integration of main, GLaDOS #2222). Final eight-file diff read; Hono only, no migration/dependency changes. No app edits by Peppy.
- CI38167822538 all five checks green; vitest14m12s. Old aaadb9d run's20-minute timeout/rerun is not the gate. Ready → existing auto-merge.yml38169039854 success; no manual merge/force.
- Main merge **4aadd8c68bd19ba5e3998c9211068a149fc34454**, **19:42:14Z**.
- Dokploy **EbttsAZWfNGPikjYQfPoA**, queued19:42:21.542Z, done19:47:55.835Z. Exact live source SHA read back.
- Hono image **sha256:db01c0637d287f96863700c7e39eba091fa9691163268934d10c7906e0c85b21**, build-log ID equals actual running image. Started19:47:54.947Z, running/restarts0/OOMfalse. No Docker HEALTHCHECK (health=null); health established through endpoints and authenticated UI, not a fictitious Docker healthy status.
- Migrator image582df3b2190a8067a0fd7bd2d38066ad25319555988d3a45c364ef2b5f80ec39, exit0; migration.run.summary applied0/failed0. GP/Secretaria/Financeiro containers unchanged from19:16:34Z.
- Five TLS probes200: app/auth; GP and Secretaria /solicitacoes-fco; Financeiro/reembolsos; KR Digital/login.
- Post-deploy recipient retention check failed: code/.env-only change from6m2pg was overwritten. Immediately reported, then separately authorized correction #2229 persisted the key with Dokploy compose.update + full readback equality and Hono-only recreate19:53:09Z, SAME1078 image. Runtime recipient exact=true afterwards; see6m2pg report. No other service restarted by that correction.
- **visually verified: yes**: authenticated Financeiro reimbursements and GP concluded FCO nº2 rendered, both previews loaded with the approved recipient after correction and were canceled. No upload, request edit/delete, or email send. PDF-prefix acceptance itself was NOT exercised by a real production upload, explicitly prohibited; CI/review cover that behavior.
