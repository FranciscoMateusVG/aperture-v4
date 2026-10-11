# EuNeném — Chá revelação in production; branches aligned

Task aperture-80sf5, 2026-10-11 UTC.

## Scope and approvals
Initial read-only investigation found the real source is FranciscoMateusVG/eunenem-engine, not EuNenem/eunenem. Prod main a7f3408 and staging 6498084 diverged 2/2: main-only promotion merges #147/#149; staging-only c218324 + #150. Main tree equalled the merge-base tree. The unrelated EuNenem/eunenem repo was 19/81 and is not used by these composes.

GLaDOS #1966 approved main→staging. PR #151 passed CI 7/7, but was closed UNMERGED when the operator clarified the request. #1969 authorized promoting Chá revelação to prod; #1973 authorized fast-forwarding staging to the resulting main SHA.

## Diff and release
Read the complete two-file #150 diff: PerfilBody.tsx makes the existing cha-revelacao slug selectable; perfil-cha-revelacao.test.ts asserts the slug and label. No migration, env, compose or other runtime changes. No backup needed.

PR #152 staging→main, CI 7/7 green (run 38142418241), normal merge at 13:20:17Z:
**e5ae77f66e5fc7244568feb17f1bfeb04eac4b14**.

Staging was an ancestor of that commit; advanced with ordinary push from the task worktree, no force. Remote readback: main = staging = e5ae77f. Tree 3b5f31f83465f67a217a59d6184941882a0f94c4 exactly equals the former staging tree; #150 preserved.

## Actual automatic deployments
No manual deploy API call. Dokploy tracks main/prod and staging/staging, autoDeploy true.

| Env | Deployment | Build queued UTC | Done UTC |
|---|---|---|---|
| prod | dwqew_Nn1JLNpysWf8wj9 | 13:20:19.361 | 13:21:01.928 |
| staging | DXDo9O0wzOkiNrDqk70g0 | 13:21:02.025 | 13:21:14.687 |

**Containers running:** both recreated, healthy, restarts 0, checkouts at e5ae77f. Actual image IDs match each build log. Prod image sha256:6e2099c8586559dbb1a3e8da6cf39b9652ca9e4efef8c4e9d622e623345cfeea; staging sha256:153abaa00935b1569827dc93d833273e7fce9ca8a66f2416c6bd4b808e6afb10. Different env-specific images are expected; equal source does not imply equal env/data.

Entrypoint reached migrations done / starting app in both; no corrupted migrations, no new migration in this release.

**Endpoints healthy:** /healthz and /api/auth/get-session HTTP 200 with valid TLS in both. /healthz is a process check, not a DB ping.

## User flow
**Visually verified: yes.**
- Prod existing authenticated Chrome session: campaigns → own dashboard → edit profile.
- Opened TIPO DE EVENTO; native menu exposes **Chá revelação** beside the existing options.
- Cancelled with Escape; selected value remained Chá de bebê. No option changed and no save.
- Staging authenticated /campanhas rendered the existing campaign list after redeploy.
- This proves existing-session continuity and DB-backed authenticated page loads, NOT a fresh OAuth/magic-link login. No logout, email or profile mutation.
- No raw user data or screenshots archived.

Unrelated probe finding reported to GLaDOS: /login redirects to the legacy origin; following it returns 404 on both legado.eunenem.com/login and staging-legado.eunenem.com/login. This is not the 2.0 login modal and was not changed by the two-file release. No remediation attempted.

No force-push, env/data writes or direct DB mutation. Prod changed only under #1969, staging aligned under #1973.
