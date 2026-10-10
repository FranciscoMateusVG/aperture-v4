# Incluir #1063 — production verification

Task: aperture-tnm8s. Date: 2026-10-10 (UTC).
Approved scope: GP stale debounce parameters fix; no migrations.

## Release
- Read both changed files: current searchParams ref + failing-first regression test.
- Exact approved head: 118a1f55540fde46bf5139eb5453f57045b2a527.
- CI 38056290293 + GitGuardian: 5/5 green.
- Marked ready; existing auto-merge workflow 38056490584 succeeded.
- Merge: 96cf8409d8d2bdc529ac8d2a4d50413a46ade0ca at 13:39:28Z.
- Configured main/autoDeploy=true path only; no manual deploy, env change or DB edit.

## Build / runtime / endpoints
- Build queued: 13:39:30.560Z, deployment _q1gHOCN5UGp3iAiba_c1.
- Done: 13:44:25.910Z.
- GP recreated 13:44:23Z, started 13:44:25Z, running; Next Ready.
- Actual GP image ID matches the deployment build log; checkout matches merge SHA.
- Hono remained running on its unchanged cached image (not recreated).
- Migrator reran at 13:44:24Z, exit 0, applied 0 / failed 0.
- Containers have no Docker HEALTHCHECK (null); readiness proven by HTTP and authenticated UI, not a fabricated Docker healthy status.
- TLS verification succeeded; GP auth redirect, app/auth, Secretaria, Financeiro, KR Digital/login all end at HTTP 200. See http.json.
- Known Dokploy metadata DB collation mismatch warning (2.36→2.41), already reported in this release batch; no remediation attempted.

## Visual acceptance
visually verified: yes.

At approximately 13:45Z, reloaded the real production GP /inscricoes-voluntarios page in the existing authenticated Chrome session after the deployment. The page renders normally: heading, status/filter pills, name search, Nome (A–Z) ordering, populated applications table and evaluation links. No blank/error page.

This was the requested page-load smoke, not a new timing-sensitive debounce E2E test; the regression is covered by the reviewed failing-first test and exact-head green CI. No applicant decisions, intake changes, edits, messages or submissions were made. No PII or screenshots archived.
