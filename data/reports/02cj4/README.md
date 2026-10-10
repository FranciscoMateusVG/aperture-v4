# PR #1060 — Voluntários por classe acceptance

Task aperture-02cj4, 2026-10-10. No database edits, no migration changes, no production form submissions.

## N3 before merge

Ran the review's exact query inside `BEGIN READ ONLY` at **12:29:44Z**, against Incluir production Postgres. Both nondeleted classes exist in **2026.2** and have `is_active=true`:

| Course | Class |
|---|---|
| empreendedorismo | Empreendedorismo e Inteligência Artificial |
| educação financeira + renda | Educação Financeira Comportamental |

Full query and non-personal rows: `n3.json`. Sent to GLaDOS before ready/merge (#1847). This establishes current class existence/status, not the historical cause of the original report.

## Release and deployment

- Read full 11-file diff plus APPROVE review `data/specs/review-incluir-vol-4882e10.md`.
- Exact approved head **4882e1044eace756e23bec008cb5323132cbdb23** and five successful checks reconfirmed immediately before ready. Existing CI: `38050734624` plus GitGuardian.
- Marked ready, then dispatched existing auto-merge workflow **38052185853**; successful after waiting for runner capacity. No workflow or runner changes.
- Merge **d0c17559a80ae4eef5de08f82f0d3f9126beba5b**, **12:39:59Z**.
- Build queued: **yes**, automatic Dokploy **2GfwolX3lcFRf_40CF5w7**, created **12:40:01.753Z**.
- Deploy completed: **done**, **12:46:01.950Z**.
- Containers running: **yes**. Hono recreated 12:45:48Z/start 12:46:00Z; GP recreated 12:45:58Z/start 12:46:01Z; GP emitted Next ready.
- Checkout exactly matches merge; actual Hono/GP image IDs match the new deployment build log. See `deploy.json`.
- These app containers have no Docker HEALTHCHECK (null), so readiness is established with actual authenticated page/data rendering plus HTTPS probes, not a claimed Docker `healthy` status.
- Migrator exited **0**, summary **applied=0, failed=0**. Unchanged Secretaria/Financeiro/Coordenador images remained running; no reason to force recreation.

## Public endpoints and visual acceptance

Endpoint healthy: **yes**. TLS verification successful and final HTTP 200 on app/auth, GP roster (anonymous redirects to auth), Secretaria/auth, Financeiro/auth, Coordenador/auth and KR Digital/login. `http.json` records the redirect destinations; redirects alone are not the roster acceptance.

**visually verified: yes**, scoped desktop check in Chrome using the existing authenticated operator session, after deployment (~12:48–12:50Z):

- `/voluntarios/por-classe` renders **2026.2**, **125 unique active volunteers**.
- **Ensino 92**: populated groups; **127 assignments in 52 groups**. Both named classes from N3 are present: Educação Financeira Comportamental currently shows **1** volunteer, Empreendedorismo e Inteligência Artificial **7**. They are not currently empty classes.
- Switched to **Suporte 23**: **37 assignments, 6 permission groups**, including empty Marketing/TI states.
- Switched to **Sem alocação 17**: **17 assignments, 1 populated group**.
- Returned to Ensino and searched **Robótica**: both **Robótica - Turma 1** and **Turma 2** visibly render **0 volunteers** with **Nenhum voluntário atribuído**. This proves the empty-class presentation on actual production data.
- Cleared the search and left the view on Ensino. No edit modal opened or data changed.
- No blank page, incomplete-response banner or visible layout fault. The reviewed transient old-Hono/new-GP contract skew was not present after deployment.

Tab counts are unique within each tab and overlap between tabs, so they must not be summed as the total. No names, CPF values, cookies or raw roster responses are copied into these artifacts. Screenshots were viewed but not archived because they contain real people. Mobile layout and production editing were not tested.

Known review notes (historical-semester copy, course-active asymmetry) remain unchanged and non-blocking; no app fixes were made by infra.
