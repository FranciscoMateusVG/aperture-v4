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

## Review follow-up (#1512)

All requested fixes landed in the same draft PRs, with failing tests first.
The six touched files, and all 19 files in the complete PR diffs, are byte-identical.
- Manifest uses the v2 bundle hash when selected; v1 hash remains the default.
- Only real button/submit controls count as actions; hidden and non-button inputs
  and form markers fail.
- Real loopback sockets avoid reverse DNS and use a 10 ms shutdown poll.
- Explicit exceptions retain validation under Python optimization; bounded
  failure reasons persist without exception messages, URLs or response bodies.
- GO requires both variables together (admission stopped), and every trial's final
  config hash must match the independently archived selector at acceptance.

Red-first: 8 failures + missing metadata helper, then a further regression test for
hyphenated marker reason codes. Green on all arms: 18 real HTTP tests, 4 pipeline
tests and 2 timing tests; the HTTP and pipeline suites also pass under `python -O`.
Local HTTP suite ~0.52 s. Native pre-push hooks were not bypassed: TS `pnpm check`
and Rust canonical check passed (57.63 s).

| Arm | New head | CI run | Untimed self-tests on Mini |
|---|---|---|---|
| ts | 0cb8f57e9bb3700b456453ea2d1b9a965c2cee38 | 37936648575 | 1 s |
| rust | 1eb498920f6fc7153d91107d617653a7523846d3 | 37936814539 | 1 s |
| phoenix | cebf8237c78c570a48701612fc567d11a43f1628 | 37937047722 | 2 s |

GitHub jobs/steps API confirms checks and GitGuardian green on each exact head;
deploy skipped as expected for draft PRs. TS before/after: 43 s → 1 s at GitHub's
whole-second timestamp resolution. `review-fixes.json` contains timestamps and
file hashes. No merge, deploy, live variable change or GO was performed.

## Final serial merge acceptance (#1532)

All three push workflows finished green through default v1 staging-smoke before
merging the next arm. These are the task-1 baselines:

| Arm | Merge SHA | Push run |
|---|---|---|
| ts | 4eb141d7d9a5bfac57c4972480a4b5bec8bcd4dd | 37937423977 |
| rust | ac6560f5d715fe98c4d64ca6d9dbe983f8c488e8 | 37937762498 |
| phoenix | 69b5400404bd69383b572e50a71ac55a09278f93 | 37938457182 |

`baselines.json` preserves the final artifact's bounded acceptance fields. Each
webhook was accepted, each endpoint became healthy at the exact merge SHA, and
real login → orders HTML/API → fixture match → logout passed. Public `/version`
was independently read back over verified HTTPS after each completed run.
Container health was not separately inspected; the gate is public readiness and
flow evidence, not a claim based on Docker status. No browser check was added:
**visually verified: no** (the approved HTTP-only acceptance scope). Phoenix
websocket acceptance is separate, as recorded by the pipeline.

Readback after all three: `TTP_SMOKE_CONFIG` still absent, `TTP_FAKE_SHA` unchanged
at `2b317be330432b40b48fec3a4bb0d108dc299da4`. No variable changes, fake reset,
production deploy or T0 enablement. v2 remains opt-in and OFF by default.
