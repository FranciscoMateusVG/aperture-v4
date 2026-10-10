# PR #1061 — fractional activities deploy

Task aperture-nhu9k, 2026-10-10.

- Full PR diff read, including approved follow-ups; review `data/specs/review-incluir-ativ-8f876e2.md` APPROVE and GLaDOS acceptance of the later format/config changes.
- Exact head `66e1d2a2aa7d589680d8e5cb79dc2d31b8be7b1b` and five green checks reconfirmed immediately before ready (CI `38053054789`, GitGuardian).
- Marked ready → existing auto-merge dispatch `38054334866` succeeded → merge **c4eb29b9a099b8815db61c9fd3309c7d82fff184**, **13:10:03Z**.
- Build queued: **yes**; automatic Dokploy **08-hPHC22mbKVi-JPv875**, **13:10:05.636Z**.
- Deploy done: **13:15:42.664Z**. No manual redeploy/config change.
- Containers running: **yes**; Hono started **13:15:41Z**, frontend **13:15:42Z**. Checkout exact merge SHA; actual new image IDs match this deploy's build log. Details in `deploy.json`.
- No app Docker HEALTHCHECK is configured; null is recorded, not mislabeled healthy. Readiness is established by HTTPS and authenticated page/data rendering. `next_ready_in_logs:false` means the bounded last-50-line sample did not retain a matching ready line, not a failed boot.
- Migrator exit **0**, summary **applied=0, failed=0**. No schema migration/data rewrite; no backup required by task.
- Endpoint healthy: **yes**; TLS verified, public app/GP/Secretaria/Financeiro/Coordenador paths redirect anonymous requests to auth (final 200); KR Digital login 200. `http.json` records exact destinations.
- **visually verified: yes**, Chrome existing authenticated operator session after deployment (~13:18Z): `/home/professor/atividades` loads the teacher surface, Painel do Voluntário, class chooser, overview cards and tabs. Opened the read-only Atividades tab; the existing activity card rendered with date, points and active status. No blank page/error banner.
- **Nothing created or modified in production**: no Nova Atividade, edit, delete, grade-save or other submission. The fractional write behavior is covered by the reviewed tests, not a production mutation. No separate teacher login/role-authorization test was performed.
- Screenshots viewed for layout but not archived; no names, student records, tokens or cookies copied into the report.
