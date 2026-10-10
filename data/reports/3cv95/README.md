# Incluir #1069 — professor notification sender scope

Task aperture-3cv95, 2026-10-10 UTC.

## Release evidence
- Approved head: 498b1d9ddfc19276253abdd349d950dcb95c424a, unchanged before ready.
- Read all four changed files and independent APPROVE in data/specs/review-1069-498b1d9.md.
- CI run 38092914145 plus GitGuardian: 5/5 green. Hono-only runtime change; no migration.
- Ready → existing auto-merge workflow 38094362034 → main **bb150e69350e1327e01e8d0b2fd825010f410347**, merged 23:15:58Z.
- **Build queued:** 23:16:00.777Z, deployment -1I2zp6ara9irGFjEZGCZ.
- **Deploy done:** 23:21:40.369Z (Dokploy deployment table, READ ONLY).
- Live checkout matches merge SHA. Hono actual image matches the build log's exported image.
- **Container running:** Hono created 23:21:26.798Z, started 23:21:39.369Z, restart count 0.
- Migrator exited 0, applied 0 / failed 0. No schema change or backup required.
- Secretaria/GP and other unchanged apps remain running on cached containers. Frontend also recreated.
- Docker health is null: these containers have no HEALTHCHECK. HTTP readiness and authenticated page rendering below are the health evidence, not an invented Docker health result.
- Hono emitted server.started. Post-probe log aggregation: info 203, debug 13, no error/fatal entries; request.end 200 × 71 and 401 × 15 (anonymous auth checks), no 5xx.

## Endpoint and user-flow acceptance
**Endpoint healthy:** TLS verification passed; app /auth and KR Digital /login 200; Secretaria/GP /notificar and Financeiro/Coordenador roots 307 to authentication then 200. See http.json.

**Visually verified: yes.** Used the existing authenticated operator Chrome session, after deploy:
- Secretaria /notificar renders the recipient filters/list and message form.
- GP /notificar renders notification users/search and the notification form.
- Both show zero recipients selected and disabled send buttons.
- No recipients selected, no form content entered, no notification submitted.
- This is a page-load smoke, not a production authorization/send test. Professor restrictions are covered by the reviewed integration tests, not exercised by sending in production.
- No screenshots, recipient names, addresses or message bodies archived in this report.

No env/config changes, manual redeploy, database writes or real sends performed by this verification. Existing Dokploy metadata DB collation warning (2.36 vs 2.41) observed again; no remediation.
