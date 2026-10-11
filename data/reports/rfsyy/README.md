# PR #1077 — aperture-rfsyy

2026-10-11 UTC; approval GLaDOS #2183.

- Exact head ab3882ad08e2bef90f6561cdbe8c89c0019edc9f; 15-file diff read in full. No migration/env/dependency changes.
- Independent review data/specs/review-1077-0b624ea.md approved production semantics but flagged a race-test flake; GLaDOS approved the ab3882ad follow-up (existence recheck →404 after concurrent deletion, neutral STALE text, deterministic interleaving test).
- Backend deletion uses department authorization + version + explicit confirmation, row lock and never-concluded guard; MinIO cleanup after commit. Production acceptance **must not execute deletion**.
- CI38164159152 all five checks green on ab3882ad; vitest16m44s, no rerun. Ready also caused the normal same-SHA CI event; no workflow changed. Existing auto-merge38165664054 waited for runner capacity then succeeded.
- Merge **f8c9e8a2d39ccac59d5aa8960d5843a2a89733ce**,19:07:33Z. Build queued **WzuJtTjKEYuVE5tIPIqYW**,19:07:36.522Z; done19:16:35.339Z. Live checkout exact SHA.
- Hono/GP/Secretaria recreated19:16:33–34Z, running, zero restarts/OOM; Docker health null (no HEALTHCHECK). Runtime images match build log: Honodbe1bf3b1c0d, GPc7c40ea13547, Secretaria8f95a4998f81. Migrator2d97612aa2f7 exited0; applied0/failed0.
- TLS HTTP200: GP/Secretaria FCO, app/auth, Financeiro/reembolsos, KR Digital/login.
- GP desktop real browser viewport **1414×837**: table1108px, parent1108px, scrollWidth1108px (no horizontal overflow). Estado, Último envio and Abrir visible for both rows; Excluir rascunho visible only for nº1 draft, absent on nº2 concluded revision1. Screenshot visually inspected, not persisted because it contains personal/financial data.
- Browser native control was interrupted by operator activity; switched to CUA dedicated extension task tab, avoiding the operator tab. No delete button clicked, no confirmation dialog opened, no requests edited, no upload/send/deletion.

visually verified: yes.
