# Incluir #1065 — coordinator Avisos production verification

Task aperture-unkn7. 2026-10-10, timestamps UTC.

## Approved release
- Exact approved head e51a27dc6d0b21300f644a62c26b562e5b23e3d5.
- Diff and re-review APPROVE read: data/specs/review-incluir-avisos-9f6d686.md.
- CI 38065893942 and GitGuardian all green (5 checks); reviewer records 2632 Hono tests, 35 coordinator tests.
- Ready → existing auto-merge 38067316880 (about 18 minutes waiting for runner, no bypass).
- Merge 398db6c7c26111104fbbdbc8217c2e8a444ea832 at 16:39:31Z.
- Configured main/autoDeploy=true verified. No env changes, manual deploy, DB edits or new migrations.

## Deployment evidence
- Build queued 16:39:34.884Z: zhLuJ9V2jT-p92YRU0SeK.
- Done 16:47:31.634Z.
- Hono recreated and running, started 16:47:30Z.
- Coordenador recreated and running, started 16:47:31Z; Next Ready.
- Both actual image IDs match deployment build log. Checkout exact merge SHA.
- Migrator exit 0, applied 0, failed 0.
- Docker HEALTHCHECK absent (null): readiness proven with probes and authenticated render, not a claimed Docker health status.
- Public HTTPS probes: coordinator /avisos correctly redirects unauthenticated users to /auth (200); GP, app/auth, Secretaria, Financeiro and KR Digital/login also 200 with verified TLS. See http.json.
- Known Dokploy metadata DB collation warning unchanged; no remediation attempted.

## Visual / safety
visually verified: yes (page render).

Opened https://coordenador-new.programaincluir.org/avisos in a new Chrome tab using the existing operator session at approximately 16:50Z. The coordinator navigation includes Avisos; heading and explanation render. The successful empty audience state reads "Nenhum aluno nas suas turmas neste semestre." No error or blank screen.

Limitation: this session did not expose a populated coordinator audience, and no dedicated coordinator test account was supplied. Thus this is the task's fallback render acceptance, NOT a claim that a populated recipient list or scoped coordinator login was tested live. No credentials fetched, no impersonation, no recipient selections, no text composed, and NO real send. Recipient scoping/send behavior remains supported by the reviewed real-auth/Postgres integration tests, not production sends.

Artifacts contain only infrastructure metadata, no recipient data or screenshots.
