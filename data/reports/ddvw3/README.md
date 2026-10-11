# GP/Secretaria Vidal dispatch gate — aperture-ddvw3

Operator approval via GLaDOS #2135/#2144/#2157, 2026-10-11 UTC.

## Scope and safety

- Deletion requests were superseded by STOP #2146. **No database or MinIO deletion, backup/export, or query of FCO rows was performed for that request.** Both FCO requests untouched. Operator will use the separately implemented UI button.
- Initial runtime readback: VIDAL_DISPATCH_ENABLED absent in GP and Secretaria, true in Financeiro. Main748f6b7 passes the env only to Financeiro; no env_file on GP/Secretaria.
- Effective live compose code/.env already contains the flag=true. No live env/credential rewrite needed or performed; adding the two passthroughs preserves all other env.
- Shared Hono financialDispatchService/VIDAL_DISPATCH_TO handles reimbursements and FCO; live recipient presence true (no address emitted). The FCO link is intentionally department-specific: GP/Secretaria /solicitacoes-fco/:id via DEFAULT_FCO_APP_BASE_URLS; reimbursements use FINANCEIRO_APP_URL, verified to match Financeiro. The FCO adapter never selects its own recipient or mail transport.

## Change and gates

- PR #1076 https://github.com/FranciscoMateusVG/monorepo-incluir/pull/1076, head ec7b22c83887b8f313befd449708984cde5c8e3d.
- Exactly +2 lines in docker-compose.new-app.yml, one in each app: `VIDAL_DISPATCH_ENABLED: ${VIDAL_DISPATCH_ENABLED:-false}`. No app code, migration, dependencies or other compose values changed.
- Red-first assertion demonstrated missing passthroughs; green after +2. Native `docker compose config --quiet` passes; JSON render asserts all three apps false by default / true when explicitly set.
- Required local frontend build attempted but fresh worktree has no node_modules (`next: command not found`). GLaDOS #2154 approved opening the DRAFT with limitation explicit and CI validation. CI38162209804 all five checks SUCCESS at exact head. GLaDOS read/approved diff #2157.
- Ready → existing auto-merge workflow38162281733, then existing merge-to-Dokploy path. No manual deploy or targeted container hot-patch.

## Production acceptance

- Merge **5245beb916beebd10e1074956ecc8d91f8f5f266**, 18:04:54Z. Dokploy **zciV5lv95RtAV3uJqwnX7** queued18:05:00.520Z, done18:09:14.615Z; live checkout matches.
- GP and Secretaria recreated18:09:13Z, both running, restart0/OOMfalse; actual env flag present=true. Images unchanged from #1074: GP81c74d2a2398 / Secretariae2433191d2e3. Docker health null (no HEALTHCHECK), not a claim of Docker healthy state. HTTP endpoints healthy.
- Native auto-deploy also recreated frontend and ran migrator (exit0); no extra manual redeploy. Hono and Financeiro retained16:33 container start times. No env rewrite, schema change or secret mutation.
- TLS probes200: GP/Secretaria /solicitacoes-fco, app /auth, Financeiro /reembolsos, KR Digital /login.
- **visually verified: yes**. GP existing session → concluded FCO nº2/revision1 → Enviar ao Vidal opens real Hono-backed preview successfully (no503). One ZIP3.2MB, original4.3MB, estimated4.4MB of9MB; correct GP detail link. Preview recipient is the same configured operator destination as Financeiro (not changed to a new Vidal address); flagged explicitly to GLaDOS.
- Clicked **Cancelar**; preview removed. Never clicked Confirmar envio. No FCO creation/edit/deletion, no MinIO cleanup, no email send. Preview can persist an authorized prepared dispatch row only. No PII screenshots saved.
