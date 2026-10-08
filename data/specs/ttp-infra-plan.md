# TTP infrastructure plan — aperture-h4yif

Date: 2026-10-08. Owner: Peppy. Protocol owner: Wheatley (`aperture-onvdj`).
Approval: GLaDOS message #1248, following operator approval. This document
records the full plan sent in #1246, with the timing IDs agreed in #1249–1250.
It is a plan, not a claim that CI or staging is already installed.

## 1. Production isolation — FIRST, before experimental merges

Read-only inventory confirmed that KR Digital production followed
`portal-phoenix` with `autoDeploy=true`. Deploying staging from a workflow alone
would NOT isolate production: experimental merges would still deploy to KR Digital.

Approved solution:

1. Verify the live source SHA, image, container, deployment and absence of an
   in-flight deployment.
2. Create `release/portal-phoenix` at that live SHA, without modifying its tree.
3. Change ONLY the production compose's tracked branch to that release branch.
   Preserve environment, domains, compose path, autoDeploy and all other config.
   Do not invoke deploy/redeploy or restart.
4. Read back config and compare the running artifact and deployment record.
   Verify TLS, health, login and authenticated orders; log out.
5. Only after that gate may implementation/test PRs merge into the portal branches.

Future actual production releases use reviewed PRs into `release/portal-phoenix`;
its merge-to-Dokploy path stays enabled. Switching production back to a now-diverged
development branch is NOT a safe automatic rollback and requires fresh approval.

### Milestone 1 evidence — completed

- Remote release branch: `d3660de5f2d3ae1261265917b219da2c5a69dab7`.
- Production compose: `9cupOIbs_V3Ynmm4kGgMF`, appName `print-portal-elixir-udkxpx`.
- Only mutation payload: compose ID + `branch=release/portal-phoenix`.
- In-memory before/after comparisons: env, domains, composePath, autoDeploy,
  appName, repository, owner, githubId, sourceType, environmentId unchanged.
- Latest deployment unchanged: `JX_rYv9E0gzCeNObpsEVe`, done
  `2026-10-08T12:58:08.582Z`; no in-flight deployment before/after.
- Container unchanged: `a99f52142b056516d682139b3f91408771761cfb1b96c2d8649ead8b72670564`.
- Image unchanged: `sha256:c84658b99885d9bf2994ddbbd29f6c6b6e24b3784d811578e8b59c45e5bec8c6`.
- StartedAt unchanged: `2026-10-08T12:58:08.198837537Z`; healthy.
- TLS `/healthz` and `/login` 200; real login → orders HTML/API 200, logout OK.
- No intentional or observed redeploy/restart. `visually verified: no`:
  authenticated HTTP was checked; the operator's Chrome dialog was not touched.
- Reported to GLaDOS in message #1251.

## 2. Identical CI structure on the Mini

The `frame` repository had **zero registered runners** at initial API inventory.
Register one dedicated frame runner on the existing Mac Mini, without moving or
reconfiguring the Incluir runners. One TTP job at a time across all three portals.
Incluir CI and backups have priority. Record external contention and invalidate
affected experimental trials rather than kill another project's running jobs.

Use already installed, pinned toolchains and existing Docker. Ask before adding
any tool or toolchain. Work only in per-task worktrees, one per portal branch.

Canonical stage IDs/names, in order:

1. `install` — frozen lockfile and explicitly reported cache outcome.
2. `lint-format` — native lint/format plus applicable architecture gates.
3. `typecheck-compile` — native typechecking/compilation gate.
4. `tests` — portal tests through actual local HTTP boundaries and synthetic data.
5. `image-build` — each portal's production Dockerfile, same arm64 target.
6. `staging-deploy` — only after prior gates succeed.
7. `staging-smoke` — same acceptance contract for all three.

PR runs stop after stage 4; merge/push runs all 7. Structure and stage names match,
but native commands differ. Do not imply the test suites have equivalent coverage.
Use existing project commands and lockfiles; application failures go back to GLaDOS
for a code owner, rather than Peppy quietly changing application behavior.

Security gate: no `pull_request_target` with PR checkout; no automatic execution of
untrusted external PR code on the operational Mini. PR/test jobs receive no deployment
credentials. Trusted post-merge deployment needs a staging-only operational identity;
an admin production credential must not be placed on the runner or in repo code.
Runner registration and token lifetime must be handled without secret output.

## 3. Three staging services and one shared fake

Approved proposed hosts:

- `staging-grafica-ts.programaincluir.org`
- `staging-grafica-rust.programaincluir.org`
- `staging-grafica-phoenix.programaincluir.org`

Create three new Dokploy compose services and one shared upstream fake after a
read-only capacity inventory of Xerox. Set equal resource limits adequate for all
three runtimes; do not blindly copy production Phoenix's 256 MiB cap to TypeScript.
One replica per portal, in-memory session state, no production database.

Use a dedicated private TTP network, never the Incluir/Hono network. The fake has
no public route or published host port. Portals use only the fake's internal origin,
with synthetic credentials distinct from production. Verify effective environment
and network membership, not merely the compose source.

Reuse `fake-print-upstream` from the benchmark, with a minimal versioned container
entrypoint, frozen synthetic fixtures and recorded source/fixture hashes. Same fake,
same data, same fixed 0 ms artificial delay. Bound/clear captured request headers;
never retain credential-bearing logs. If deployment needs functional application
changes rather than infra packaging, ask GLaDOS to assign the builder.

## 4. Deployment gate and artifact truth

Staging `autoDeploy=false`: a branch webhook must not race ahead of CI. The approved
workflow triggers the corresponding staging compose only after gates pass, follows
its deployment ID, then verifies the actual running source/artifact.

Initial proposal preserves Dokploy's native build path: CI `image-build` validates
the Dockerfile on the Mini; Dokploy rebuilds during `staging-deploy`. Report that
second build explicitly. This is **not** immutable promotion of the CI-built image.
No new registry is assumed or silently introduced. Image publish is recorded as
`not_performed`, not assigned a fictional zero-duration successful event.

Verify the installed Dokploy version's exact-SHA targeting capability before
implementation. Concurrent branch changes or a served SHA different from the
requested SHA must fail/invalidate the run, never be silently reported as success.
If immutable image promotion requires another service/tool, propose it separately.

## 5. Secrets and smoke

Generate staging passwords/tokens, store only in Dokploy/Infisical, fetch ephemerally
in the trusted smoke path. No values in YAML, command arguments, logs, report JSON,
screenshots or task notes. Confirm a staging-scoped access mechanism before wiring
the workflow; do not solve access by lending it the production admin token.

Common smoke:

- valid TLS and expected host;
- `/healthz` 200;
- `/login` 200;
- real staging login;
- `/orders` HTML and `/api/print/v1/orders` 200;
- exact synthetic fixture ID set, not simply any nonempty response;
- logout.

Phoenix additionally verifies exact-Origin WebSocket upgrade and LiveView join;
record this separately from the common comparable smoke. Document visual acceptance
honestly; HTTP/HTML checks are not browser visual verification.

## 6. Timing artifact contract

Publish `ttp-timings.json` per run, including on failures where the runner can finish
artifact upload. Missing/unstarted/offline runs remain missing evidence, not success.
Wheatley's protocol owns implementation, local check, review and rework timing.
CI records only observable events, linked by PR/source SHA/run ID.

Proposed schema version 1:

- repo, branch, source_sha, event, run_id, run_attempt;
- toolchain versions, physical runner identity, cache hit/miss, external contention;
- workflow_created_at, job_started_at, job_finished_at;
- stages: id, status, started_at, finished_at, duration_ms;
- image: build_started_at, build_finished_at, image_id, publish=not_performed;
- deployment: compose_id, deployment_id, requested_sha, observed_sha,
  created_at, finished_at, image_id, healthy_at;
- smoke: individual outcomes, fixture_match, completed_at;
- failure details without sensitive payloads; skipped stages explicitly marked.

Use UTC timestamps and monotonic local duration measurements. Distinguish queue,
execution, deployment, readiness and smoke completion. Setup, cache restore/save,
artifact upload and any Dokploy rebuild must not disappear from end-to-end totals.
Clock uncertainty between GitHub, Mini and Xerox is documented rather than hidden.

## 7. Acceptance, operations and remaining gates

After setup, one reviewed trivial equivalent change PR per portal proves the full
PR → merge → CI → correct staging artifact → smoke chain. This fixture PR is explicitly
authorized by the task and is not the real TTP experiment.

Acceptance: three live staging hosts, three complete successful chains, valid timing
JSON, synthetic upstream isolation, final production readback unchanged except the
approved branch setting. Report each milestone to GLaDOS. Close code portions with
reviewable PRs; keep infrastructure task open until actual acceptance is proved.

Wheatley's experimental T0 is blocked until all three stagings, timing JSON and
production protection are validated. Subsequent real trials are serialized and use
at least three paired real features, with rotated order, rather than unauthorized
branch resets to replay one feature. Endpoint is production-like **staging**, not
three actual production releases.

On staging failure: retain evidence and last good artifact; rollback only through
the approved path, no deletion of Dokploy services. Never change production to fix
a staging problem. Escalate missing narrowly scoped credentials, unsupported exact
SHA pinning, insufficient capacity or required new tooling before proceeding.
