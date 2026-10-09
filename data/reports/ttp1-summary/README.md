# TTP task 1 — three-arm campaign

| Arm | TTP | Review fix rounds | Merge → smoke | CI contention |
|---|---:|---:|---:|---|
| ttp1-ts | 2131.942s | 1 | 89.730s | None by post-hoc API |
| ttp1-rust | 2647.158s | 0 | 267.785s | Rust PR stages 26.677s overlap; operator accepted |
| ttp1-phoenix | 1964.639s | 1 | 124.694s | None by post-hoc API |

## Push stages (seconds)

| Arm | Install | Lint | Compile | Tests | Image | Deploy | Smoke |
|---|---:|---:|---:|---:|---:|---:|---:|
| ttp1-ts | 2.898 | 3.470 | 1.617 | 5.361 | 5.143 | 14.744 | 3.677 |
| ttp1-rust | 0.367 | 4.867 | 1.642 | 9.931 | 60.179 | 102.010 | 3.440 |
| ttp1-phoenix | 1.394 | 2.579 | 1.585 | 5.240 | 24.468 | 43.933 | 3.469 |

All explicit merge→smoke buckets and full CI attempts are in the JSON and per-arm archives; unattributed=0 in all three. T0 through merge includes implementation, PR/checks/review and fixes; no invented isolated coding/review durations. TS one fix round; Rust zero; Phoenix one (/open null after collect).

Rust CPU contention: 26.677s is the entire duration of the four overlapped PR stages, not measured slowdown or queue wait; no time subtracted. Known process detector bug (versioned Runner.Worker path) superseded by authoritative GitHub jobs audit. TS and Phoenix clean. Permanent background services retained; authorized Hermes administrative windows recorded without subtraction.

All deploys accepted via real TLS, exact /version, login, v2 HTML, four PDF hashes, action and logout; visually_verified:false. Three feature implementations, one task each: these numbers do not establish a general framework ranking. Production KR Digital release untouched. CI images are not promoted; Dokploy rebuilds. Usage unavailable, not zero.

Final configuration: keep v2 + current seed per GLaDOS #1733. No return to now-obsolete v1 smoke.
