# kvy0a — optional v2 smoke acceptance (2026-10-09)

Infra-only, not a campaign trial and not live v2 feature acceptance.

| Arm | Live revision | Default v1 | v2 against old baseline | Logout |
|---|---|---|---|---|
| TS | 26dadebbfc725fb0db56c3f139bac0888fa2fb9e | PASS | expected failure, feature_v2_html | yes |
| Rust | 2d32a0395b1bae90cbd6a600b7cb802603ea795d | PASS | expected failure, feature_v2_html | yes |
| Phoenix | 204b1b80abfc47d8855b5423a8ccf5b87f7a2922 | PASS | expected failure, feature_v2_html | yes |

Real HTTP through each public staging origin, actual password loaded only into
memory from the staging secret store, Origin/CSRF/cookie session and logout.
The old home redirects; strict no-redirect v2 smoke rejects it. Local real HTTP
positive/negative tests separately exercise marker assertions and PDF byte hashes.
No password, cookie, response body or login token is included in the evidence.

`staging-smoke-acceptance.json` records the full safe smoke results. The fake's
`fake-manifest.json` was byte-identical before/after all six probes: boot
76fa9fb1-9749-4efb-bbca-8ef398789834, generation 3, finished empty-history scenario
left by prior fake acceptance. No reset/start/checkpoint was performed; this is
why the negative live probe selected empty-history rather than inventing an open
batch. The scenario's positive behavior is verified locally for all checkpoints.

Local red-first: original smoke ignored enabled v2 and failed 18 assertions plus
one missing-feature-field error. New helper: 13 HTTP/fixture/config tests, 3 pipeline
tests, 2 timing tests pass. Pipeline resume test uses actual git/filesystem and
proves a changed variable does not alter the frozen selector; tampering fails.
TS full `pnpm check` passed (including build, codegen drift, coverage and examples).
Infrastructure tests run outside the timed language `tests` stage.

No live GitHub variable changed, no portal/fake redeploy, no app code/dependency
change, no production access mutation. `TTP_SMOKE_CONFIG` is currently absent;
`TTP_FAKE_SHA` still holds the previous v1 pin. At campaign GO, the owner must set
it to the approved v2 pin along with the per-trial selector/manifest metadata;
this task deliberately does not change live variables.

**visually verified: no.** HTML/HTTP proof is not CSS, interaction, responsive or
LiveView websocket proof. Before/after fake manifest correlation remains a separate
required administrative gate; CI cannot attest private lifecycle metadata itself.

Marker handout: `data/specs/ttp-smoke-markers.md`.

## Draft review handoff

- TS: https://github.com/FranciscoMateusVG/frame/pull/21 — e652c9f7e250485ca6bc4179b2416dd9f3bca97f
- Rust: https://github.com/FranciscoMateusVG/frame/pull/22 — 78988e2fd78d4e4da18f827639a4a0e724a2c4a1
- Phoenix: https://github.com/FranciscoMateusVG/frame/pull/20 — 9d67eceb9801cef83898ee74891101f6afaa0f08

All 19 changed files checked byte-identical across the three commits. TS and Phoenix
PR checks + GitGuardian green; Rust checks in progress at handoff. Rust's local
canonical pre-push gate also passed (227.12s, clippy/real-Postgres codegen drift,
workspace coverage, tests, examples and hooks), without bypass. All remain drafts;
no merge, deployment or live selector enablement performed.
