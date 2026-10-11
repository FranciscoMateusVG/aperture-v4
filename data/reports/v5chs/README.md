# PR #1073 — pre-merge gate

Task: aperture-v5chs. Evidence collected 2026-10-11 UTC.

- Approved head: `4298a04cb1fb96ba67c91865f9709693da04df99`.
- Diff and independent review read. No SQL migration; additive JSON formatVersion.
- CI run `38150123085`: GitGuardian, drift, mobile and PII checks SUCCESS; vitest CANCELLED.
- Vitest job `114501755523`: 15:12:05–15:32:32Z. Annotation: `The job has exceeded the maximum execution time of 20m0s`.
- Test step: 15:13:04–15:32:18Z; dependencies installed successfully beforehand.
- PR remains DRAFT. No ready, merge, deploy or retry performed. GLaDOS informed.
- Build queued: no (release not merged). Container verification: not started. Endpoint verification: not started.
- visually verified: no. Chrome reserved by the operator; report-detail task x67th also awaiting browser availability.
- Planned production smoke: open an existing GP FCO request read-only, inspect fixed identification. Do not use Nova solicitação (it creates a row), upload, save or conclude.

## Authorized retry

GLaDOS #2051 authorized one `gh run rerun 38150123085 --failed`, after reconfirming the same head. Executed once. A second timeout is a stop gate; no additional retry is authorized.

## Release accepted

- Authorized rerun attempt 2 passed: vitest 15:33:27–15:51:58Z. All 5 checks green, approved head unchanged.
- Ready → existing auto-merge run38153086240; merge **73a90343458f1e864a67d6e938ff450bc7922602**, 15:53:16Z.
- Build queued `_wzrfdYoY3Uzix18GJv9H` at15:53:21.594Z; done16:02:15.262Z.
- Live checkout exact merge. Hono, GP, Secretaria running; restarts0. Docker health null (no HEALTHCHECK).
- Build-log images match running containers:
  - Hono `sha256:36a46881c87eaa09f31f5d4210df4faa558285a865fa2fb70f21a09d74287edb`, started16:02:13.877Z.
  - GP `sha256:57a9aeaf03b9cfe81b53ae226bab471f91d27a9293c559f3b0ce0641946e3ccd`, started16:02:14.286Z.
  - Secretaria `sha256:c263a0530c2505bcf9526a6a7f22504b7dede450bb9548a624e35a86c3cc96cb`, started16:02:14.306Z.
- Migrator exit0, applied0/failed0 at16:02:13.417Z.
- TLS/final HTTP200: app/auth, GP/Secretaria solicitacoes-fco, grafica/login. Anonymous protected probes follow auth redirects.
- Authenticated GP: opened existing draft nº2 (no creation). Identification visibly shows fixed Programa Incluir / Gestão de Pessoas; no CPF/registro or Conveniar/contrato input. Screenshot inspected, not saved. No edits, uploads, save, conclusion or sends.
- **visually verified: yes.**
