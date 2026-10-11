# Incluir deployment + CI speed: read-only findings and proposal

Task aperture-6mo0n. 2026-10-11. **PROPOSAL ONLY — no build/workflow/service changes performed.** Code reference: main `4aadd8c68bd19ba5e3998c9211068a149fc34454`. Next step requires GLaDOS approval; normal infra PR, preserving merge-to-Dokploy.

## What the live evidence actually says

Read six latest deployment rows/logs for new-app (`_A6rI-GEm9oF8ysIojm0O`). Durations are createdAt→finishedAt, including checkout/build/swap, NOT sum of BuildKit steps (steps overlap/share vertices).

| Deployment / release | UTC start→end | Total | Frontend next build | Frontend recursive chown |
|---|---|---:|---:|---:|
| EbttsAZWfNGPikjYQfPoA / #1078 |19:42:21.542→19:47:55.835|334.3s|57.1s|239.0s|
| WzuJtTjKEYuVE5tIPIqYW / #1077 |19:07:36.522→19:16:35.339|538.8s|147.7s|240.8s|
| zciV5lv95RtAV3uJqwnX7 / #1076 |18:05:00.520→18:09:14.615|254.1s|35.1s|197.3s|
| flSBM2Ops2lFeErTqd3wp / #1074 |16:24:35.690→16:33:34.073|538.4s|160.2s|221.0s|
| _wzrfdYoY3Uzix18GJv9H / #1073 |15:53:21.594→16:02:15.262|533.7s|150.9s|227.1s|
| z3KJnZ2Cf7EDnZAQg7m7B |14:29:43.048→14:48:50.456|1147.4s|63.2s|631.8s|

These are 4m14s–19m07s, not always15–20min. The longest sample had mostly cache misses; the reason for that cache state is NOT established. No prune/cache reset was done.

### Main measured waste: legacy frontend Dockerfile

`apps/frontend/Dockerfile` is single-stage, `COPY packages ./packages` before install, then **`COPY . .` before next build**, ending in **`RUN chown -R nextjs:nodejs /app`**. Consequently backend-only #1078 and compose-only #1076 still rebuilt frontend + recursively chowned the whole workspace. The latter alone costs197–241s on recent warm runs,632s on the slow sample. This is a stronger target than adding caches which already exist.

### Other services/cache

- All app build definitions are considered by Compose; **not every image is rebuilt/recreated on every merge**. #1078 GP/Secretaria/Financeiro kept19:16:34 container start times; Hono changed19:47:54. Cached vertices matter.
- #1078 attributed cached/total BuildKit vertices: frontend12/20, GP27/31, Secretaria32/34, Financeiro27/29, Coordenador23/25, Hono19/28. Shared Hono/migrator vertices can be attributed to either label, so these are diagnostic vertex counts, not independent full-service hit rates.
- Hono hot #1078: domains build9.6s, Hono build3.5s, `pnpm deploy --prod`44.4s (shared/migrator label), runtime node_modules copy24.3s, image exports14.9s each. #1077 Hono deploy84.1s, node_modules copy78.6s, exports44.5s.
- #1077 Next build stages: GP233.1s, Secretaria225.0s, Financeiro216.6s, Coordenador216.2s. packages/ui changed: those rebuilds are expected, not simply unnecessary all-app rebuilds.
- Slow14:29 sample: dependency install230.7–244.3s for multi-stage services; builder `COPY --from=deps /app`344.5–352.5s. Resource/I/O contention is plausible, not proven from these logs alone.
- **pnpm BuildKit store mounts already exist**, shared `/root/.local/share/pnpm/store/v3`; dependency manifests precede app source in Hono/GP. Hono and GP use pnpm9.12.3. Simply adding the same cache or generic layer-order advice would not fix the measured issue.
- BuildKit already interleaves services; do NOT blindly increase parallelism on the4-OCPU production host. No new registry, runner or deployment orchestration proposed.

## CI: real tests dominate, not dependency linking

Source `.github/workflows/ci.yml`, `apps/hono-app/vitest.config.ts`, `tests/helpers/test-db.ts`; API jobs and projected logs, no full secret-bearing log dump.

| Run / job | Runner | Job duration | Fetch / install | Test step |
|---|---|---:|---:|---:|
|38167822538 /114554042949 (new1078)|runner-2|14m12s|41s /1s|12m47s|
|38165212552 attempt1 (old1078)|runner-2|20m08s, canceled by20min limit|43s /1s|18m58s reported; timeout makes this incomplete|
|38164159152 /114543107948 (1077)|runner1|16m44s|not extracted|not extracted|
|38165663619 /114547582259 (1077 ready event)|runner1|19m39s|not extracted|not extracted|

- New1078 Vitest:146 files passed;757.62s (transform1.19s, imports120.34s, tests623.51s). Turbo2tasks,0cached. Broad `http/app.ts` dependency fanout explains why an upload change still selects many tests; don't replace with naive filename filters.
- Slowest reported files include Vidal dispatch31.4s, forwarding17.6s, FCO14.5s. Not one giant31s test alone accounting for12min; sequential repeated integration setup matters.
- Integration is explicitly `fileParallelism:false`, per-test/hook30s, each helper call starts real Postgres16 and runs the migration registry. Existing rationale: parallel containers previously overloaded Mini and made hooks flaky. Unit project remains parallel.
- Proven contention: old1078 runner-2 interval18:46:26–19:06:34 overlapped1077 runner1 at18:31:49–18:48:33 AND its duplicate ready-event run18:53:10–19:12:49. This proves concurrent jobs, NOT the exact slowdown attributable to contention. Latest1078 run is a differentSHA and not a controlled benchmark.
- `ready_for_review` deliberately retriggers fullCI on the sameSHA to wake auto-merge. This spent another19m39s on1077 while old1078 ran. Preserve exact-head gates; changing this trigger needs auto-merge coordination, not merely deletion.
- Unit/integration use real boundaries. No mocks, coverage reduction or test disabling proposed. pnpm fetch41–43s is secondary; install1s means another dependency cache cannot explain/save the12–19min test stage.

## Proposed order (approval required)

### A — small infra PR, frontend build scope/ownership first (recommended)

1. Replace broad source copy with explicit frontend + real workspace dependency closure/root config/assets. Move package source after cached manifest/install layers. Retain all build args, Sentry secret mount, routes and runtime files.
2. Remove whole-workspace recursive chown; root-owned read-only dependencies are fine only after verifying runtime writes. Establish ownership at copy/create time and only for actual writable Next cache/output directories. Preserve non-root user.
3. Test with real image builds: cold baseline, unchanged rebuild, Hono-only change and frontend/shared-package changes. Assert Hono-only changes do not invalidate frontend Next/chown layers, shared deps DO; boot actual frontend, auth/routes/assets and any writable cache. Secret mount must remain absent from final image.
4. Keep same compose and automatic merge-to-deploy. No Dokploy watch-path/service split yet.

**Expected opportunity, not a promise:** recover much of197–241s chown and35–57s unnecessary Next work on warm narrow changes; total constrained by Hono's parallel critical path. Cold sample has632s chown opportunity but no guarantee. Measure before/after, don't sum overlapping timings. Risk: omitted workspace/runtime files or incorrect permissions. Rollback: revert infra PR through normal merge/deploy; existing images remain an emergency rollback reference under explicit authorization.

### B — CI reliability + avoid duplicate heavy work (separate infra PR)

1. Preserve failing behavior and exactSHA checks. Add bounded timing artifacts for selected files/setup/test completion; no test bodies, secrets or PII.
2. Propose20→30min job cap as a temporary reliability cushion (NOT a speedup); keep test/hook30s unchanged. First confirm global auto-merge waiting timeout still accommodates it.
3. Coordinate ready-event handling with existing auto-merge: if the exacthead already has completed successful requiredCI, wake merge without repeating heavy tests; otherwise runCI. Red-first workflow tests for draft→ready, stalehead, failed/pendingCI, and newcommits. No skipped requiredcheck disguised as success. If native workflow cannot safely preserve the gate, retain duplicate work until a reviewed solution exists.
4. Do NOT shard blindly across the same overloaded Mini. After baseline timing, an approved isolated experiment could split unit/integration and cap integration concurrency at2 with unique DB/network namespaces. Keep real PG/MinIO; accept only repeated complete-suite equality and lower wall time without hook flakes/resource exhaustion. Sharing a migrated templateDB needs an app/test owner and separate review, not an infra-only shortcut.

Expected saved duplicate work in observed1077: up to19m39s of Mini job occupancy (not equal to user wall-time savings). Cache-only gain is bounded by ~41sfetch in the latestsample. Two-way sharding theoretical lower bound is about half the parallelizable fraction, NOT a committed target; current evidence does not justify enabling it. Risks: stale-green merge, pending-job cancellation, duplicate-test omission, container contention. Rollback: revert workflow PR; don't stop others' jobs, change runner scheduling, or mutate tests while unapproved.

### C — defer larger changes

Frontend standalone multi-stage, filtered pnpm deploy/turbo prune and remote cache can reduce image copy/export cost, but need dependency-closure/runtime validation; not prerequisite toA. Per-service Dokploy splits/watch paths change deploy coordination/migration gates: explicitly defer. No new tooling or server config now.

## Sources and limits

Live logs under `/etc/dokploy/logs/compose-override-solid-state-port-349ude/` for the six start times above; read-only deployment rows. GitHub API exact runs/jobs above and repo main4aadd8c. Banked: `dokploy-inflight-build-looks-like-orphaned-deploy`, `monorepo-incluir-main-autodeploys-on-merge-confirmed-2026-08-02`; mempalace `peppy/decisions/mac-mini-outage-2026-08-06` (capacity/backup caution, not current build evidence). No load tests, installs, cache pruning, server mutations or source implementation in this task. Existing unrelated DokployPG collation warning left untouched.
