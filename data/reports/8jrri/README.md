# Incluir #1066 — backup, deployment and observation

Task aperture-8jrri. 2026-10-10 UTC.

## Backup before merge
Mini: /Users/franciscogoncalves/backups/incluir-postgres/incluir-2026-10-10-pre-1066-165045.pgdump.gz
- 3,301,361 bytes; custom-format pg_dump + gzip, streamed off-host.
- pg_restore --list: exit0, 1089 TOC lines. This validates the archive TOC, not a full restored DB drill.
- No restore or database data mutation performed.

## Release and runtime
- Approved head fa68a9866cac14a6c6a7f9757f2396bdde135470; CI5/5, re-review APPROVE read.
- Ready → configured auto-merge38069325355 → main c8c84b811847ed090637559d6dbdf2d826feaa83 at16:52:42Z.
- Build queued16:52:44.619Z, deployment pEfzWYy3ecPv-qLRSQFBq done17:02:36.901Z.
- Hono, Secretaria, GP and Financeiro recreated/running. Actual image IDs match build log; checkout exact merge SHA.
- Migrator exit0: 20261015_073_solicitation_forwardings applied, 1 success/0 failures.
- Read-only DB check confirms migration ledger, solicitation_forwardings table and routing_version column.
- Docker HEALTHCHECK absent; HTTP readiness and browser verified separately.
- Public TLS probes all passed, including all3 requests inbox auth redirects, app/auth and KR Digital/login.

## Visual smoke
visually verified: yes.

Authenticated operator Chrome session, after deployment:
- Secretaria /solicitacoes loaded its populated inbox. Opened an existing Outros/Pendente request; enabled Encaminhar button is visible. Closed without saving.
- GP /solicitacoes loaded populated inbox, counters and filters.
- Financeiro /solicitacoes loaded populated inbox, counters and filters.
- NO forwarding, status change, message, upload or save. No screenshots/PII archived.

## Ten-minute Hono watch
17:03:07.885226Z →17:13:07.937367Z (~600s), polls every60s:
- 147 completed requests;
- 0 HTTP5xx, 0 pool-acquisition timeout matches, 0 unhandled_error;
- Hono remained running; restart count0.

Parsed real logger field msg=request.end plus status (the first draft observer used event; corrected promptly and rescanned the same full window). Timeout scan matched pool/acquisition/connection-timeout phrases across stdout+stderr without printing bodies.
This is observed current traffic, not a stress/load test or proof against every future peak.
No rollback, restart, env or timeout configuration change performed.
