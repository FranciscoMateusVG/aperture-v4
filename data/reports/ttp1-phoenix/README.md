# TTP task 1 — Phoenix preflight (not a completed trial)

T0 **not before 2026-10-09T17:30:00Z**, per GLaDOS #1643. Exact readiness timestamp/runners in preflight.json. Baseline69b5400404bd69383b572e50a71ac55a09278f93, push37938457182 green. Fresh real HTTPS baseline explicitly mode=v1 passes version/health/login/orders HTML+API/logout. Explicit v2 negative on old baseline fails with302 redirect and logs out; it is not a failed trial pipeline or accepted v2 feature. WebSocket/visual acceptance separate.

Rust final evidence archived, then finish→reset(cancel)→start→checkpoint(cancel). Phoenix generation6, same boot76fa9fb1-9749-4efb-bbca-8ef398789834, same74e677c source/image/freeze/bundle/clock. Live DTO/history/fourPDF hashes equal TS and Rust. LOT-0003 open2items, residual/previouslyCancelledIn and LOT-0001 cancelled history. Seed d0439cb9a8b053f8afd10a46ba8806e7b2bfa807b1ce0d16ebaede395b626d5b.

Config ttp1-phoenix applied/readback-equal; fakeSHA unchanged. Canonical config hash ceef6049a05f1875470c92aa80f60cecaa83f8032c6014757f6054eea7a7010b. Raw admin manifest hash9c6cc407ea716e3aa5fd3c34918ba07c554b8bd1fc18c90ca4f4e7ed4c71c330; unchanged by reads. Same baseline-warm policy and spec hashes.

## Window and known limits

Expected CI17:50–18:20Z for T0~17:30. Avoiding completed observed~16Z E2E (ended15:57:02), nominal17Z+25min timeout margin, and observed~22Z band. No Incluir/frame job running or queued at final readiness snapshot. GitHub schedule can be delayed unpredictably; this is a planned low-interference window, **not a guarantee**. Authoritative post-hoc GitHub jobs API checks both registered repos/three runners, including jobs started beforeT0. The in-process detector misses versioned bin directories and is unchanged during campaign by decision#1633.

Watchdog every5min and GoogleUpdater hourly remain permanent load; backups (local05:30–06:45), weekly MinIO Sunday06:20 and housekeeping Sunday04:00 are outside expectedCI. Full inventory/history in ../ttp1-rust/mini-schedule-inventory.json and schedule-history.json. No workflows stopped or altered.

Priority Hermes v1.1 installation7dl0c finished ON17:17:57.411Z before PhoenixT0; existing service background load remains, real vision pending live smoke. No frame source/workflow/fake change. visibly_verified:false / visually_verified:false; no claim of T1 yet.
