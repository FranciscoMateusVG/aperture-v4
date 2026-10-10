# Incluir #1067 — CSV export deploy

Task aperture-pn919, 2026-10-10 UTC. Started after #1066's ten-minute Hono watch.

## Release
- Approved head5aee59990f3b7ff30cf95ffd605c28d7239bf3ff unchanged; CI38067557116 + GitGuardian5/5.
- Read runtime diff and review-incluir-export-5aee599.md APPROVE.
- Ready → auto-merge38070889184 → main344aebea9972a35bcaf726920f031361b420ed8b at17:14:20Z.
- Build queued17:14:23.127Z; deployment pfyeWjvRyRYhCBOCsqPTb done17:20:17.888Z.
- GP and Hono recreated/running, actual image IDs match build log, checkout exact merge SHA. GP Next Ready.
- Migrator exit0, applied0/failed0; no new migration.
- Docker health null (no HEALTHCHECK); public TLS/HTTP probes passed and authenticated flow verified.

## One real download
visually verified: yes.

GP /voluntarios/por-classe, 2026.2, existing authenticated operator session:
- Roster renders and Exportar CSV is visible.
- Clicked export exactly once; Chrome reported voluntarios-por-classe-2026-2.csv complete.
- Opened/read the local downloaded bytes with a strict UTF-8 CSV parser (not Excel).
- 15,870 bytes; UTF-8 BOM; semicolon delimiter; CRLF; 185 data rows, all9 columns.
- Exact header: Semestre;Aba;Núcleo;Grupo;Horário;Sala;Coordenador(a);Nome;Status.
- Núcleo/Horário/Coordenação/Sem alocação preserved; no replacement character.
- No forbidden CPF/contact/DOB/id header; no email/UUID shape detected. Names intentionally ARE present: this is not an anonymous export.
- Deleted the exact test download immediately after validation; verified absent.
- Only metadata/header/booleans archived in csv-validation.json; no names, raw CSV or screenshot retained.

No recipient edits, messages, production forwards, env changes or manual redeploys.
