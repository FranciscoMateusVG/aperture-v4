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

Milestone 2: `frame-ttp-mini` is now registered and online, labels
`self-hosted/macOS/ARM64/frame-ttp`, at `mini:~/actions-runner-frame`. It uses the
native user LaunchAgent and the existing 2.337.0 distribution, without copying
another runner's configuration or credentials. Incluir runners were untouched.
The registration token was consumed ephemerally by the native config command.

## 3. Three staging services and one shared fake

Approved proposed hosts:

- `staging-grafica-ts.programaincluir.org`
- `staging-grafica-rust.programaincluir.org`
- `staging-grafica-phoenix.programaincluir.org`

Create three new Dokploy compose services and one shared upstream fake after a
read-only capacity inventory of Xerox. Inventory: approximately 12.3 GiB available
RAM and 46 GiB free disk on Xerox; 29 GiB free disk on the Mini. GLaDOS #1258 approved
512 MiB and 0.5 CPU per portal, 256 MiB and 0.5 CPU for the fake; builds serialized.
One replica per portal, in-memory session state, no production database.

Use a dedicated private TTP network, never the Incluir/Hono network. The fake has
no public route or published host port. Portals use only the fake's internal origin,
with synthetic credentials distinct from production. Verify effective environment
and network membership, not merely the compose source.
Use Dokploy's native `isolatedDeployment=true` for each portal's ingress network,
so Traefik can reach it without attaching it to the shared production network.
The external shared `frame-ttp-private` network must remain internal to TTP.

Reuse `fake-print-upstream` from the benchmark, with a minimal versioned container
entrypoint, frozen synthetic fixtures and recorded source/fixture hashes. Same fake,
same data, same fixed 0 ms artificial delay. Bound/clear captured request headers;
never retain credential-bearing logs. If deployment needs functional application
changes rather than infra packaging, ask GLaDOS to assign the builder.

## 4. Deployment gate and artifact truth

**Amendment approved in GLaDOS #1266:** the installed Dokploy v0.30.2 rejects its
per-compose webhook when `autoDeploy=false`. New staging services instead use
`sourceType=git`, the public repository URL, no GitHub App linkage, and
`autoDeploy=true` to accept only the service-specific webhook. The global GitHub
App handler selects `sourceType=github`, so ordinary pushes do not bypass CI on
these services. The workflow invokes the scoped webhook after gates pass and
verifies the source revision of the actual running app.

Initial proposal preserves Dokploy's native build path: CI `image-build` validates
the Dockerfile on the Mini; Dokploy rebuilds during `staging-deploy`. Report that
second build explicitly. This is **not** immutable promotion of the CI-built image.
No new registry is assumed or silently introduced. Image publish is recorded as
`not_performed`, not assigned a fictional zero-duration successful event.

Source audit of v0.30.2: the webhook's SHA is log metadata, NOT a checkout pin;
the build clones the configured branch HEAD. Concurrent branch changes or a served
SHA different from the requested SHA must fail/invalidate the run, never be
silently reported as success. The compose builder does not automatically inject
that source SHA as a build arg.

Wheatley owns `aperture-v5zq0`: `GET /version` returns `{revision}` from a constant
baked into each image. CI passes `--build-arg BUILD_SHA=$GITHUB_SHA`; when no arg
is supplied, the Dockerfile derives it from narrowly admitted `.git/HEAD`, refs
and packed-refs metadata. Never admit `.git/config`, follow worktree pointer files,
or include any `.git` in final images. Assert that absence in the image test.
Runtime env cannot override the version. Unknown revisions fail staging smoke.
If immutable image promotion requires another service/tool, propose it separately.

## 5. Secrets and smoke

Generate staging passwords/tokens, store only in Dokploy/Infisical, fetch ephemerally
in the trusted smoke path. No values in YAML, command arguments, logs, report JSON,
screenshots or task notes. Confirm a staging-scoped access mechanism before wiring
the workflow; do not solve access by lending it the production admin token.

OIDC is supported by the existing Infisical and configured without a bootstrap
secret in GitHub. Configuration is not yet a successful workflow authentication:
that remains a pilot acceptance gate.

- Isolated project: `frame-ttp-staging`, ID `a6731202-78c1-47b0-b440-7175362284d5`.
- Machine identity: `frame-ttp-ci`, ID `17fac71f-97ad-4e77-b4bd-4aab818968ae`;
  organization role `no-access`.
- Custom role `ttp-staging-reader`: read/readValue of secrets only at `/` in the
  project's `staging` environment, no writes or production-project membership.
- OIDC issuer/discovery: `https://token.actions.githubusercontent.com`;
  audience `https://github.com/FranciscoMateusVG`; subject
  `repo:FranciscoMateusVG/frame:environment:ttp-staging`; bound repository,
  event `push`, and ref `refs/heads/portal-*`; token TTL/max TTL 600 seconds.
- GitHub Environment `ttp-staging` has exact deployment branch policies for
  `portal-ts`, `portal-rust`, `portal-phoenix`. No GitHub secret was stored;
  environment variables hold only endpoint/identity/project/environment metadata.
- Three generated portal password keys and one fake service-token key were stored
  directly in Infisical staging and round-trip verified without emitting values.
- Prove OIDC login and scope-denial behavior in the real pilot before claiming ready.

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

**Observability limit, agreed with Wheatley #1274:** the scoped webhook response
does not expose deployment ID or internal timestamps; `/version` proves source
revision, not image identity. CI therefore records those unavailable fields as
null with `not_exposed`, never estimates them as exact events. Webhook requested/
accepted, first matching health+revision (`healthy_at`), and `smoke.completed_at`
are directly observable. Accepted-to-healthy includes the opaque Dokploy rebuild.
The local CI image ID is known. Administrative read-only correlation of remote
deployment/image records is a separate acceptance observation, not a reason to
give CI a general Dokploy token.

Source references for the installed version's behavior:

- [Per-compose webhook](https://github.com/Dokploy/dokploy/blob/v0.30.2/apps/dokploy/pages/api/deploy/compose/%5BrefreshToken%5D.ts)
- [Global GitHub handler](https://github.com/Dokploy/dokploy/blob/v0.30.2/apps/dokploy/pages/api/deploy/github.ts)
- [Compose builder](https://github.com/Dokploy/dokploy/blob/v0.30.2/packages/server/src/utils/builders/compose.ts)
- [Infisical OIDC](https://infisical.com/docs/documentation/platform/identities/oidc-auth/general)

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

## 8. Implemented security review and initial staging inventory (2026-10-08)

The independent security review (#1289, #1296) supersedes the initial single-job
shape: **checks** has contents:read only, no Environment, no OIDC and no GH_TOKEN
in its subprocess environment. **deploy** needs checks, runs only on branch push,
uses the staging Environment/OIDC, and scopes GH_TOKEN to webhook polling/report.
The real repository fork-PR approval policy is now `all_external_contributors`,
verified via API readback. The workflow's same-repo/owner guard is defence in depth,
not a fork security boundary. Artifact/metadata failures remain visible.

PR/push cache keys and native cache paths are separated. Deploy uses clean source
without restoring native build caches. Each deployment cleans up only its own CI
image tag in an always step (no prune). Infrastructure self-tests are outside the
measured portal tests stage. Timing JSON lives outside source, in RUNNER_TEMP;
the initial CI lint failure and its real-process regression/fix were retained.

Concurrency is event+branch only: a PR cannot cancel a merged deploy. There is no
global GitHub job group, because its single pending slot silently cancels older
pending jobs. Cross-arm serialization is the one dedicated runner plus the
protocol's one-trial-at-a-time rule. Cancellations remain explicit evidence.
Residual risk: checks and deploy share a persistent OS user; a compromised approved
dependency could leave a process to inspect later env. Separate users/ephemeral
runners are not approved in this scope. HTTP admin endpoints are tailnet-only.

Dokploy project `Ew-3xWGpFl_C6WSdbBT5z` / staging environment
`O9-2FEfSP5thqnvvf17RE`:

| Arm | Compose ID | appName | Source branch |
| --- | --- | --- | --- |
| TS | b4pfCd9tQzxb895kNUz2M | frame-ttp-ts-0wfyq1 | portal-ts |
| Rust | 4jcXyzl-pQGGM4keBTATn | frame-ttp-rust-kb6dww | portal-rust |
| Phoenix | -VZ3xccHfAJbpIWROr4sf | frame-ttp-phoenix-zmbtfj | portal-phoenix |
| Shared fake | Rgwavc94qNGNuSqLy4HVj | frame-ttp-fake-htlpkm | staging/ttp-fake |

The fake ref is frozen at `2b317be330432b40b48fec3a4bb0d108dc299da4`,
autoDeploy=false. Canonical fixture SHA256:
`9d1ab88ca294c4a446cce579e21a538e6a78f430b45770a71022c0a344093f6d`.
Every manifest records both. The private header/body fixture-hash probe runs at
acceptance and before each trial block (#1292); the BFF does not forward the
header and CI cannot claim that probe without an administrative observation.

Private internal bridge `frame-ttp-private` is `192.168.160.0/20`. Three isolated
public-ingress bridges are `frame-ttp-ts-0wfyq1` (192.168.176.0/20),
`frame-ttp-rust-kb6dww` (192.168.192.0/20), `frame-ttp-phoenix-zmbtfj`
(192.168.208.0/20). The fake joins ONLY the internal network. No Hono/prod network.

Approved additive Traefik pre-connect (#1298): same container `e3d6c3a386ea`, no
restart/redeploy/config edit. Before: dokploy-network, infra-minio-6b6568,
zz-iso-canary-twgimo. After: same three (IPs unchanged) plus only the three staging
ingress bridges. Actual proxy addresses are 192.168.176.2 / 192.168.192.2 /
192.168.208.2, stored as **exact IPs** in respective portal envs; Rust rejects CIDR.
All five prod routes before/after returned 200 (financeiro/GP/secretaria via /auth,
KR Digital via /login). Existing production portal was not redeployed.

TS infra PR #9 merged at `7c52fc62a865267d259cab8ff36342a67153bcb0` after
exact-head checks passed; first push pipeline is in progress. Rust/Phoenix DRAFTs
#10/#11 await final checks. No claim of completed portal pilot yet: actual OIDC,
matching deployed revision, timing JSON, trivial uncounted PR/merge, and browser
acceptance remain required. The private fake itself is running healthy; authenticated
internal GET returned the one synthetic order and the expected header/body hash.

## Final infrastructure acceptance — 2026-10-08 18:00 UTC

All three uncounted pilots are green. TS #12/run37813047465 (post-hoc timing
enrichment retained separately), Rust #17/run37819626377, Phoenix #18/run37820307470.
The shared JSON-session smoke correction and automatic timing are deployed to
all three. Every complete timing partition has unattributed=0. No campaign
feature trial has run; these pilot times are not comparative language results.

Consolidated evidence: [ttp-infra-acceptance.md](ttp-infra-acceptance.md) and
[ttp-infra-acceptance.json](ttp-infra-acceptance.json). Final RO server readback
proves all four staging containers healthy, intended limits/networks, current
service credential values absent from logs; production deployment/container/
image unchanged. Current branch revisions: TS26dadebb, Rust2d32a039, Phoenix204b1b80.
Frozen fake2b317be and production release d3660de5 unchanged. Phoenix real TLS/
HTTP/LiveView join and Origin rejection proven. Login pages visually verified;
authenticated orders HTTP/WS-only, accepted by GLaDOS#1325.

Retain the failed Rust bootstrap37815283038: it exposed an infra smoke assumption,
not an application fault. The same live artifact failed the old form probe and
passed the common JSON-session probe. No application code was changed.
