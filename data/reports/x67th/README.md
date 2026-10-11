# Incluir #1072 — report-detail parser deployment

Task aperture-x67th, 2026-10-11 UTC. **Accepted: read-only visual check passed.**

- Read all 3 changed files; approved head 8344e4c5561a32b953ac0408ddd19ad82c79c5ff unchanged. Frontend envelope parsing + real PG regression; no migration/env changes.
- CI 38147156462: 5/5 green. Ready → existing auto-merge 38147374879 success.
- Merge main **312d6493c9fb352d2a204994d7aadec8ba00ad88**, 14:29:40Z.
- **Build queued:** 14:29:43.048Z, deployment z3KJnZ2Cf7EDnZAQg7m7B.
- **Deploy done:** 14:48:50.456Z. Slow dependency installs, COPY from deps (~349s) and frontend layer export (~173s); continued without intervention. Server readback during build: 69GB disk available, ~10GB memory available.
- Exact live checkout matches merge.
- **Frontend running:** image sha256:eba00dedcc0864e069e6025ec14ff61b4743a5e457d28aa947f66bac45ac794d matches build log; started14:48:49.220Z, Next Ready, restarts0.
- Hono running: image sha256:a09248d296fe0e1c21ee54ca2a82b60e6001a1e2a194caa4b347ab1880c846a6 matches build log, restarts0.
- Migrator exited0: applied0/failed0. No new migration.
- Docker health null (no HEALTHCHECK); do not describe as Docker healthy.
- **Endpoints healthy:** TLS verification passed and final200 for app/auth, Secretaria/GP /notificar, Financeiro root and KR Digital/login. Protected routes redirect to auth anonymously.
- **Visually verified: no (pending).** Requested already-approved report c57d1d0d-de80-40f2-84ab-b36040fe368d. CUA detected the operator changing Chrome and interrupted before a reliable detail render was observed. Stopped rather than competing for the browser; GLaDOS notified #2033. No approve/reject or report edits.

## Final visual acceptance

After GLaDOS #2061 confirmed Chrome was free, opened the existing approved report directly in the authenticated browser at ~15:44Z. Title, approved badge, description, reproduction steps, area and admin resolution note rendered normally; no Zod/envelope error. Screenshot inspected, not saved (contains personal data). No actions, edits or status changes.

**visually verified: yes.** Task complete.
