# PR #1062 — volunteer applications search / A–Z

Task aperture-nkl9w; verified 2026-10-10, serially after nhu9k.

## Release

- Read full PR diff and review/re-review (`review-incluir-vol-3ecd4c3.md`, `review-incluir-vol-8e07894.md`; final APPROVE).
- Approved head **8e07894cac933075efcb2c933314f257f55da58b** and five green checks reconfirmed immediately before ready (CI **38053068537**, GitGuardian).
- Ready → existing auto-merge dispatch **38055260864**, successful → merge **f02c91447f11a485284c5b790c0cf219788ee012** at **13:26:15Z**.
- Build queued: **yes**, automatic Dokploy **nh19Jl0MmD7sUW1hVEs5J**, **13:26:17.891Z**.
- Deployment done: **13:32:32.003Z**.
- Containers running: **yes**, Hono started **13:32:30Z**, GP **13:32:31Z** with Next ready. Checkout SHA exact; actual running image IDs match the deployment build log (`deploy.json`).
- Docker HEALTHCHECK is not configured on these app containers, so Docker health is null; readiness proven through live page/data and HTTPS instead.
- Migrator exit **0**, **applied=0, failed=0**. No migrations or production configuration/data edits.
- Endpoint healthy: **yes**, TLS verified and public probes final 200; anonymous protected paths redirect to auth. `http.json` retains destinations, not bodies.

## Authenticated browser acceptance (~13:33–13:35Z)

**visually verified: yes**; Chrome existing operator session, `/inscricoes-voluntarios`:

1. Queue loads with **Nome (A–Z)** selected by default. First **25 displayed rows** verified alphabetically ordered after case/accent normalization, using only the UI accessibility text in memory. No applicant names archived.
2. Name fragment `ana` entered in search. Debounce updated URL to `?q=ana`; **9 displayed rows**, every displayed name matches the fragment. Order remained A–Z.
3. Opened one application's read-only detail link. **Voltar para a fila** links back with `q=ana`; followed it and confirmed the same search input/order.
4. Reopened the detail, used the browser's Back command, and confirmed the searched A–Z list returned correctly.
5. Cleared search; URL returned to the plain queue, input empty, **25 displayed rows** restored after debounce. No search reappeared.

No application was approved/rejected/waitlisted, no intake settings changed, no reveal-full or contact-copy action used, no form submitted. Detail content was not logged or saved. Browser screenshot viewed for layout, not archived because it includes personal data. This is a scoped desktop acceptance, not a complete mobile/history/concurrency suite.

The non-blocking review notes remain: the narrow typing/filter-click debounce race and the old recent-sort tie behavior were not changed or tested in production.
