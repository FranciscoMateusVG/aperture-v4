# Vidal recipient switch — aperture-6m2pg

Operator decision relayed by GLaDOS #2211; Hono-only immediate recreate authorized #2218 because #1078 needed integration with main.

- Authorized destination: `fvberlim@gmail.com`, shared by reimbursement and FCO financialDispatchService. `VIDAL_DISPATCH_TO` parsing supplies the entire recipient list. `createVidalMailer` maps only message.to into sendEmail; SendEmailOptions/client.send have no CC/BCC fields or additional recipient injection. This checks the app transport, not third-party mailbox forwarding rules.
- Source `/etc/dokploy/compose/compose-override-solid-state-port-349ude/code/.env`, regular root-owned0644 (pre-existing permissions left unchanged). Replaced exactly one VIDAL_DISPATCH_TO line; all remaining bytes and mode/owner preserved; native rendered Compose Hono recipient exact.
- Protected0600 rollback contains ONLY the previous recipient line (no credentials): `.vidal-recipient.pre-6m2pg-20261011-192201Z` in that code directory. First Python precheck had a bytes.sub typo and stopped before any env mutation; corrected and verified before recreate.
- Existing native command: `docker compose -p compose-override-solid-state-port-349ude -f docker-compose.new-app.yml up -d --no-deps --no-build hono-app`. Exit0. No build queued, no migration, no whole-stack redeploy.
- Hono recreated **19:22:28.633988629Z** at existing f8c9e8a runtime image `sha256:dbe1bf3b1c0dc0451045e7b7bcd34019c045dfa8de2c69e2a4a2fe2caed82069`. Running/restarts0/OOMfalse, Docker health null (no HEALTHCHECK). Actual env exact recipient=true, recipient_count1. GP/Secretaria/Financeiro/Postgres/migrator start times unchanged.
- HTTP200: app/auth, GP/Secretaria FCO, Financeiro/reembolsos.
- **visually verified: yes (real CUA preview UI)**. Financeiro Avisar Vidal and GP FCO nº2/rev1 each displayed exactly the approved recipient, no503. Financeiro Cancelar completed. FCO preview tab became unavailable before Cancelar, so no cancellation click is claimed there; no Confirmar envio action was attempted or performed in either app.
- No email sent, no real upload, no request edits/deletes. Preview creation may persist prepared-dispatch state; old dispatch history is deliberately unchanged. No PII screenshots persisted.
- Re-check recipient retention after the forthcoming #1078 merge-to-deploy; its new head is bb25356d (GLaDOS #2222).

## Persistence correction — 2026-10-11 (GLaDOS #2229)

The initial operation above was transient, NOT a durable env change. The #1078 Dokploy deploy regenerated code/.env and reverted the recipient. The post-deploy equality check caught it; reported immediately, no sends or unsolicited remediation. Task reopened.

- Native authenticated `compose.one` returned 65 actual newlines and exactly one VIDAL_DISPATCH_TO line. The earlier SQL projection was not authoritative (it reported no such line); no secret-bearing response was printed. The API read, not that projection or code/.env, is the source-of-truth evidence.
- `compose.update` changed ONLY that line to the approved destination; HTTP200. Subsequent `compose.one` HTTP200 asserted the ENTIRE returned env exactly equals the intended payload (all other bytes/newlines preserved). This proves the next deploy's persisted configuration; a future deploy has not yet been observed.
- Synced only that key in the generated code/.env for the authorized immediate Hono-only native recreate. `up -d --no-deps --no-build hono-app` exit0. This is a generated-file synchronization AFTER the durable API update, never a substitute for it.
- Hono started **19:53:09.114533554Z**, image `sha256:db01c0637d287f96863700c7e39eba091fa9691163268934d10c7906e0c85b21` (#1078 main4aadd8c), running/restarts0/OOMfalse, actual recipient exact=true. GP/Secretaria/Financeiro/Postgres starts unchanged; five public probes200.
- Both actual browser previews displayed `Para: fvberlim@gmail.com`; **Cancelar completed in both** this time. No Confirmar envio clicked, no upload/delete/edit. Existing dispatch history is untouched. **visually verified: yes** (preview UI; no real delivery tested).
- Credential supply used the documented Infisical→native curl chain with env-based header expansion, private temporary responses and cleanup. No credential printed or left in a report. First command was rejected before execution due to a cleanup command; next stopped before credentials/network at an occupied local port; an independently owned free local-forward port was used, leaving the existing listener alone.
