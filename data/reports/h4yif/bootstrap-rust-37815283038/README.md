# Preserved failed bootstrap

Rust merged SHA 861cac82413f758dfad3623b5c771cec5bd57789; run 37815283038.
Image build and deployment succeeded; public /version matched. Smoke failed
on an infrastructure assumption: hidden `_csrf` and form POST /login, whereas
Rust uses the common JSON session API. No application regression inferred.

The original artifact is retained unchanged, including its misleading nested
smoke.status=running; the stage and GitHub conclusion correctly say failure.
On 2026-10-08 the extracted original HTTP probe failed against the same live
Rust artifact. The corrected GET/POST/DELETE /api/session probe passed on that
unchanged Rust artifact and TS 72282b78 (actual cookies, exact Origin, CSRF
rotation, authenticated HTML/API synthetic fixture and logout). Credentials
were read natively into memory and passed over stdin, never saved or printed.

Infra correction: TS PR #15 f1de81d; identical mirrors Rust ebf2c8e and Phoenix
ef17d45. GLaDOS approved #1321. New CI evidence will explicitly record smoke
failure/checkpoint instead of leaving running. This failure is not discarded.
