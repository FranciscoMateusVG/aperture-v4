# Incluir deploy/CI optimization — 2026-10-11

Plan: `data/specs/incluir-deploy-speed-plan.md`. Scope approved GLaDOS #2236; independent review `data/specs/review-1079-1080.md`, approvals #2240/#2243.

## A — #1079 production result

Head f3fdbc54e085590a3375d94e9134df4ce34d5f73. CI38170761459 5/5 green. Ready→native auto-merge38171154848, main **f713c48b218cbd9b3e3077d3ad7764bdfa8de3a2**, merge20:11:48Z. No direct merge/force/manual prod deployment.

Dokploy **dBlgTBq1Q9rcOvdZl5wT3** queued20:11:50.498Z → done20:14:14.384Z = **143.886s (2m24s)**. Frontend install34.8s, domains build6.6s, relink2.8s, Next build36.2s, cache-only chown0.2s, image export52.8s. The new dependency-layer key required a real install, so this is not an all-cache deployment.

| Observed deployment | Wall time | Ownership step |
|---|---:|---:|
|Before: #1076 compose-only|254.095s|197.3s|
|Before: #1078 Hono-only|334.293s|239.0s|
|After: #1079 frontend infra|143.886s|0.2s|

Observed wall reduction43.4% vs1076,57.0% vs1078. **Different changes and cache states, not a controlled benchmark or guaranteed future latency.** The targeted ownership step fell197–241s→0.2s; no claim that overlapping step sums equal wall time. A subsequent legitimate CI-only release can verify full frontend cache reuse; no synthetic production commit will be made.

- Live frontend image **sha256:1e774ab322e2c68f301715a6828dce25b8de2d427d17187434c08b2c53258353**, matching build log; started20:14:13.987877368Z, running/restarts0/OOMfalse. No DockerHEALTHCHECK; endpoint/user-flow evidence below.
- Hono retained image db01c0637d... and19:53:09 start; GP/Secretaria/Financeiro remained unchanged. Migrator sameimage, reran20:14:12 and exited0.
- Recipient equality still true after Dokploy deployment: durable6m2pg correction survived. No env modifications here.
- Six HTTP200 probes: app/auth, app/seja-voluntario, GP/SecretariaFCO, Financeiro/reembolsos, KRDigital/login.
- **visually verified: yes**. Real Chrome with existing operator session: /auth→/home, fully rendered navigation, notices, semester classes, card/calendar; screenshot inspected without persisting PII to report. No form submission/send/upload/delete.

Local pre-push: red3→green4 contract tests; Dockerfile drift pass; real production image build, nonroot1001/cache writable/deps read-only/no.git/secretmount. An unrelated Hono source canary produced EXACT same frontend image014eb3d72997. Isolated internal Docker network, current Hono image and migrated ephemeral PG: /health200, frontend/auth200HTML + staticJS200. Initial no-upstream probe500 was corrected by bringing the real dependencies and valid synthetic auth config (no bypass). Temporary containers, testPG and network removed; no external production data/credentials used.

## B — #1080 CI change (deployed; next-real-PR observation pending)

Approved head **b1e5ab0a4bc6d89bc44651dfdc4228c543c539e0**, CI38171285022 5/5 green. Ready→native auto-merge38171468582 requested under #2243.

- ready no longer repeats heavyCI; metadata-only pull_request_target uses trusted main only (no PR execution).
- Latest exactSHA CI + five requiredchecks, draft/base/fork/head guards, atomic --match-head-commit. No force/admin/delete-branch.
- Independent review caught ownworkflowcheck self-veto. Added failing tests first (3red), fixed exact workflowName filtering →17/17 green. Other workflow pending still blocks; ownworkflow cannot supply missingrequiredcheck. Native check-only API readback refused draft1080. Real unchanged frontend production build also passed before push.
- Job cap20→30min is a reliability cushion; per-test/hook30s and sequential integrations unchanged. No sharding.
- **New ready-path behavior is NOT yet witnessed.** Next real approved PR will exercise it; do not create a synthetic PR/commit or mark an unrelated draft ready. If an external check finishes afterCI with no later trigger, retain unmerged status and use existing manual dispatch only under the normal release authorization.

### B activation blocker (20:16:03Z)

Native auto-merge38171468582 failed: GitHub refused the App token changing `.github/workflows/ci.yml` without `workflows` permission. At that point PR1080 remained open/ready, exact approved b1e5ab0a, CI5/5 green and mergeable. Reported immediately to GLaDOS; Peppy did not retry, bypass or expand permissions.


### B activation and cached production deployment

GLaDOS #2247 merged the exact approved head using the operator's native gh token with workflow scope, normal merge plus --match-head-commit. GitHub readback confirms main **96d9090a764a042d30c25477241680cb4c0a60fe**, merged **20:17:51Z**. Workflow-changing PRs require an appropriately scoped operator token: this auto-merge App cannot merge those changes. No App permission expansion was performed.

- Build queued: Dokploy **LDpiAIic4kAt1Fr1wFBha**, 20:17:54.849Z.
- Deployment done: 20:18:06.846Z, **11.997s**. Log ends with Docker Compose Deployed success; checkout is exactly 96d9090a.
- Frontend install, source copies, domains build, Next build and ownership step are all **CACHED**. Export reuses exactly **1e774ab322e2c68f301715a6828dce25b8de2d427d17187434c08b2c53258353**. This is the promised legitimate workflow-only release proving unrelated changes do not rebuild frontend.
- Running artifacts: frontend/Hono/GP/Secretaria/Financeiro images and process starts unchanged; all running, zero restarts/OOM. These apps have no Docker HEALTHCHECK, so container-running and endpoint-health are reported separately. Postgres Docker health is healthy. Migrator reran at 20:18:05.707Z and exited 0.
- Endpoint healthy: all six earlier HTTPS probes returned 200 again.
- **visually verified: yes** after B. Existing-session Chrome /home renders navigation, notices, classes, card and calendar; no mutation or send.
- New ready-trigger behavior remains **unproven until the next real approved PR**, explicitly accepted as passive follow-up by GLaDOS #2247. No synthetic PR or production commit. Task closed as instructed after deployment verification.

Measured production outcomes: first optimized frontend release **2m24s** (including actual install/build), subsequent unrelated workflow-only release **12s** (cache hit and no app recreation). Compare the first release cautiously with the earlier 4m14s–5m34s observations; scopes/cache states differ. The direct ownership-step improvement is 197–241s → 0.2s.
