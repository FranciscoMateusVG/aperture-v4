# Incluir — 11 resolved reports approved

Task aperture-08y6a. Explicit GO: GLaDOS #1988, 2026-10-11.

## Preflight
Read the deployed bb150e69 implementation before mutation:
- admin-reports.ts:390–432: admin-only approval, audit reports.approve.
- user-report-repository-postgres.ts:1211–1217,1259–1342: guarded pending→approved; writes admin_notes, reviewed_by, reviewed_at, updated_at.
- No email, notification, job, webhook or BEADS creation in that call chain. Documentation also marks author notifications as deferred.
- Optional notes field, max 2000 characters. Status is **approved / Aprovado**, not shipped / Concluído.

## Execution and readback
Used the existing authenticated admin browser session and the native reports board. **Eleven individual approvals**, one selected row and one reviewed resolution note at a time. Each returned the success toast and disappeared from the pending list. No batch of multiple reports and no direct DB writes.

Window: **14:03:39–14:05:40 UTC**. The exact notes and IDs are in readback.json. Mapping follows the export order; #9 includes both #1062 and #1063, #6 has the exact Suporte explanation, #11 accurately describes earlier #917 delivery.

Independent PostgreSQL readback under BEGIN READ ONLY:
- All 11 IDs: approved, expected note byte-for-byte, reviewer present, reviewed timestamp populated.
- Pending overall: **0**.
- Reloaded board with Pendente + Tudo filters: “Nenhum relato encontrado pros filtros aplicados.”

**Visually verified: yes.** No notification/email operation was invoked. No raw author/contact data or screenshots archived.

## Existing UI anomaly
Direct report detail /home/admin/reports/:id fails with Zod missing id/userId/kind (likely response-envelope mismatch). Reported to GLaDOS before mutations (#1990). The ordinary board's single-row approval works; no application patch or workaround API was introduced.
