# TTP infrastructure acceptance — aperture-h4yif

Accepted 2026-10-08: three isolated staging services and three successful uncounted delivery pilots. **No comparative campaign trial has run.**

## Pilot stages (seconds)

| Stage | TS | Rust | Phoenix |
|---|---:|---:|---:|
| install | 3.022 | 0.317 | 1.216 |
| lint-format | 3.570 | 3.344 | 2.062 |
| typecheck-compile | 1.646 | 0.701 | 1.467 |
| tests | 5.295 | 5.798 | 5.366 |
| image-build | 3.906 | 32.671 | 6.833 |
| staging-deploy | 26.160 | 84.481 | 21.440 |
| staging-smoke | 2.991 | 2.977 | 2.951 |

## Complete merge → smoke partition (seconds)

| Bucket | TS | Rust | Phoenix |
|---|---:|---:|---:|
| cache_restore | 13.000 | 46.000 | 5.000 |
| cache_save | 0.000 | 1.000 | 0.000 |
| dispatch | 3.000 | 3.000 | 3.000 |
| evidence_report_upload | 3.060 | 2.238 | 2.197 |
| handoff | 5.000 | 5.000 | 4.000 |
| job_finalization | 12.000 | 4.000 | 4.000 |
| job_overhead | 4.409 | 3.520 | 4.559 |
| job_teardown | 0.000 | 0.000 | 1.000 |
| queue | 193.000 | 4.000 | 4.000 |
| setup | 17.000 | 14.000 | 14.000 |
| timed_stages | 46.556 | 130.253 | 41.302 |
| unattributed | 0.000 | 0.000 | 0.000 |
| **Total** | **297.024** | **213.010** | **83.058** |

TS’s original ~250-second non-stage gap is accounted for, chiefly 193 seconds queue. No time is silently assigned to Dokploy: its queue/rebuild/readiness already sits inside staging-deploy. The small monotonic-vs-wall difference is explained in each JSON.

## Delivery evidence

- ts: [PR #12](https://github.com/FranciscoMateusVG/frame/pull/12) → `bdf3f78eb98ebe4e7c9d6988e75c3ef044256240` → [run 37813047465](https://github.com/FranciscoMateusVG/frame/actions/runs/37813047465), all seven stages green; [JSON](../reports/h4yif/pilot-ts-37813047465/ttp-timings.enriched.json).
- rust: [PR #17](https://github.com/FranciscoMateusVG/frame/pull/17) → `2d32a0395b1bae90cbd6a600b7cb802603ea795d` → [run 37819626377](https://github.com/FranciscoMateusVG/frame/actions/runs/37819626377), all seven stages green; [JSON](../reports/h4yif/pilot-rust-37819626377/ttp-timings.json).
- phoenix: [PR #18](https://github.com/FranciscoMateusVG/frame/pull/18) → `204b1b80abfc47d8855b5423a8ccf5b87f7a2922` → [run 37820307470](https://github.com/FranciscoMateusVG/frame/actions/runs/37820307470), all seven stages green; [JSON](../reports/h4yif/pilot-phoenix-37820307470/ttp-timings.json).

TS pilot predates automatic timing and the common session smoke: its original artifact is preserved and separately enriched from post-completion GitHub APIs. Runs 37814847857 and 37817268329 prove the automatic partition and corrected JSON authentication respectively. No TS re-pilot was required by GLaDOS.

Rust failed bootstrap 37815283038 is preserved, not discarded. The smoke incorrectly assumed hidden `_csrf` plus HTML form routes. Real HTTP red→green on the same Rust artifact proved the infra-only correction. All variants now use GET/POST/DELETE `/api/session`, exact Origin, rotated CSRF, cookies, no redirects, and still validate login HTML and authenticated order HTML/API.

## Live acceptance

- Build queued and completed: scoped CI webhook → Dokploy done; administrative deployment IDs/timestamps in [server readback](../reports/h4yif/acceptance/server-readback.json).
- Containers running and healthy: TS/Rust/Phoenix each 512 MiB, 0.5 CPU, one replica; each only its isolated ingress + private fake network. No host ports or production network attachment.
- Endpoints healthy: TLS, healthz/login 200 and exact current baked revisions in [HTTP readback](../reports/h4yif/acceptance/http-readback.json).
- Main flow: real staging login, one frozen synthetic order in API and HTML, logout; all three CI artifacts prove it. Phoenix additionally WebSocket 101 with exact Origin and LiveView phx_join ok; wrong Origin 403 ([probe](../reports/h4yif/bootstrap-phoenix-37818600152/acceptance.json)).
- Visually verified: **yes for login pages** in Chrome; **no for authenticated orders** (real HTTP/WS acceptance, explicitly accepted by GLaDOS). No credential entered into browser automation.
- Native in-memory log comparison found no configured password or service-token values in current container logs. No raw service logs or secret values saved.

## Frozen fixture and production boundary

- Shared fake remains `staging/ttp-fake` at `2b317be330432b40b48fec3a4bb0d108dc299da4`, autoDeploy=false, internal network only, 256 MiB/0.5 CPU.
- Fixture SHA256 `9d1ab88ca294c4a446cce579e21a538e6a78f430b45770a71022c0a344093f6d`; header + authenticated count rechecked before this pilot block ([proof](../reports/h4yif/pre-pilot-rust-phoenix-fake.json)). Every manifest records SHA/hash. Delay 0 ms; read-only synthetic data, no Hono/prod data.
- KR Digital still tracks release/portal-phoenix at d3660de5. Same production deployment, container, image and StartedAt; no restart/redeploy. All five production route probes returned 200 directly or after auth redirect.

## Security and operations

- Public fork policy all_external_contributors read back; same-repo YAML guard defence in depth. Single dedicated online runner plus one-trial-at-a-time protocol serializes; Incluir takes priority. Event+branch concurrency groups cannot cancel a pending merged deploy from a PR.
- Checks job has no Environment/OIDC/GH_TOKEN; deploy is push-only, gated by checks, protected staging branch policies, staging-only OIDC role, TTL600s. Real OIDC login and both production denial probes passed on each arm. No general Dokploy token in CI.
- Scoped webhook, public-git sources and exact baked /version detect branch races. BUILD_SHA/source mismatch fails; final-image no-.git asserted during CI.
- Separate PR/push cache namespace; current-run image removed in always cleanup. Persistent shared runner user remains a documented residual risk (no isolation claim).
- See [approved plan](ttp-infra-plan.md) and each branch’s infra/ttp/README.md for operations, scope and rotation. Recheck fake header/hash and single-runner/Incluir-idle gates before each campaign block. Do not advance the frozen fake or production release as part of a trial.

## Measurement limits

- These documentation-only pilots validate delivery, not comparative language performance. Cache states and historical queue differ.
- TS pilot timing was enriched after completion using the same helper; original retained. Later TS push validates common JSON-session smoke.
- Stage durations are monotonic; breakdown partitions wall time ending at smoke completion. GitHub steps have whole-second resolution.
- CI-built image is not deployed: Dokploy rebuilds. CI image ID is known; remote deployment/image IDs not exposed to scoped webhook; separate administrative RO correlation retained.
- Persistent runner OS user shared by checks/deploy is an accepted residual risk. HTTP control plane only over Tailscale.
- Browser visually verified login pages only; authenticated orders through real HTTP and Phoenix LiveView WS, not visual.
