# PR #1059 — Notificar deployment acceptance

Task: aperture-610qu. Verified 2026-10-10, after 12:26Z deployment.

## Release

- Approved PR head: `e0eebcd8395bdb4e348748cbb0d3e87b678c8ab5`; exact head checked immediately before marking ready. All five checks passed (CI run `38050077392`, plus GitGuardian).
- Independent review: `data/specs/review-1059-e0eebcd.md`, APROVADO; six-file diff read.
- Marked ready; existing `auto-merge.yml` dispatched as run `38050759527`, successful. No manual squash override or direct main push.
- Merge: `bd24027c6e88ac95632f231de2cf7006110f2113` at **12:07:25Z**.
- Frontend-only release, no migration changes. No backup required by this task.

## Deployment / artifact

- Build queued: **yes**, automatic Dokploy deployment `NXT5h3gCbmRheU2R3vgtW`, created **12:07:27.587Z**, after the merge.
- Build/deploy completed: **done**, **12:26:23.159Z**. No manual deploy, configuration change or intervention.
- Dokploy checkout SHA equals merge SHA. Secretaria and GP image IDs are present in this deployment's build log and match the actual running containers (see `deploy.json`).
- Containers running: **yes**. Secretaria and GP recreated **12:26:18Z**, started **12:26:21Z**, both emitted Next ready logs.
- These app containers have **no Docker HEALTHCHECK**; Docker health is null, not a fabricated `healthy`. Readiness is established by running processes, boot logs, public HTTPS and authenticated browser page loads.
- `hono-migrate`: exited **0**; summary **applied=0, failed=0**, as expected.
- Other standalone app containers also recreated and running; full metadata in `deploy.json`.

## Endpoint and page acceptance

- Endpoint healthy: **yes**. Verified TLS and HTTP 200 for app `/auth` and KR Digital `/login`; Secretaria/GP `/notificar` and Financeiro/Coordenador `/` correctly redirect anonymous clients to `/auth` (final 200). See `http.json`. Anonymous redirects alone are not the page acceptance.
- **visually verified: yes**, scoped to both affected `/notificar` pages, in Chrome with the operator's pre-existing authenticated session, after deploy completion (~12:28Z).
- Secretaria: actual Notificar screen rendered; recipient filters/list, subject and message form visible; **0/475 selected**, empty message, disabled send button. No blank page or error banner.
- GP: actual Notificações de Usuários screen rendered; filter/search/list and title/message/type/expiration form visible; **0/169 selected**, disabled send button. No blank page or error banner.
- No recipients selected, no form filled, **no notification send invoked**. Bulk sending in production was deliberately NOT tested. The compact payload regression is covered by the reviewed isolated tests, not a real production send.
- Browser screenshots were observed for layout verification but are not archived because they contain real recipient data. No names/emails/cookies are copied into this report.

## Observation

The read-only Dokploy metadata query emits a PostgreSQL collation mismatch warning (database 2.36 vs OS 2.41). Reported to GLaDOS in message #1835; no remediation performed. It did not prevent the deployment.
