# Hermes v1.3 rollout — aperture-v31gj

Approved SHA: **472728584504231d227bf20b18dfe5e735501794**.
Authorization: GLaDOS #1798 and task acceptance, explicit operator decision.
Runbook: mcp-for-claude docs/hermes-wa-v1.3-rollout.md.

## Accepted behavior / limits

Every owner-admitted self-chat, peer-DM or group invocation uses last-ten context + bounded quote/media, one PRIVATE run, and replies in the invoking chat. This can expose private tool output in a group and accepts prompt-injection risk from history/media. This is the explicit operator decision, NOT a claim that data labeling is a security boundary. Tool allowlist/DENIED_TOOLS unchanged; no new capabilities. Owner-only admission, fixed destinations, live identity, replay/claims, effect serialization, harness pin and quiescent stop retained.

## Actual-runtime gate

Exact approved source and synthetic tests copied to an isolated temporary directory on the Mini, installed pinned OpenClaw reused, temporary directory removed afterwards.
Actual gateway Node **v25.9.0**: **165/165 pass**, zero failures/cancellations/skips; 4212.47825ms, exit0. This is the dedicated Hermes suite, not a claim of repository-wide tests passing.
Full runtime delta read; no app-code edits by Peppy.

## OFF / backup / deployment

Surgical switch false; parsed config equality proves only enabled changed. Gateway stopped gracefully. State query-only: 12 done +2 failed claims,0 effects, integrity ok, no active claims/open handles/listener.
Private backups (Mini,0600):
- ~/.openclaw/openclaw.json.pre-v31gj-on-20261010-113855Z
- ~/.openclaw/openclaw.json.pre-v31gj-off-20261010-113900Z
- ~/openclaw-migration-backups/hermes-v31gj-src-20261010-113900Z.tgz (29762 bytes; prior v1.2)
- ~/openclaw-migration-backups/hermes-v31gj-state-20261010-113900Z.tgz (2736 bytes)

All12 approved module hashes verified; source-hashes.json. Transform installed, gateway restarted OFF. No dependency/config schema migration, state reset, .env/Node/WAHA session/webhook change. No synthetic message sent. Operator does the separately authorized live smoke.

## OFF probe results

All pass:true on the FIRST attempt:
- tool: openclaw,8256ms,before/admitted/after=1,full10 hook context fields,inflight0.
- none: openclaw,3763ms,no hooks/tools,inflight0.
- abort: openclaw,4105ms,settled105ms after abort,before/admitted/after=1,inflight0.
Exact tools.effective PRIVATE25/PUBLIC1 for dedicated probe agents, transcript files cleaned, no codex-home. The probe profiles remain unchanged; they are not the new WhatsApp routing policy. No standing flake exception was needed.

## Delivered

**472728584504231d227bf20b18dfe5e735501794 ON at2026-10-10T11:40:39.245Z**, readback11:40:46.758039Z. Plugin loaded; Slack configured/running; zero SERVICE_DOWN since final startup; no codex-home. Config readback equals prior config except enabled:false→true.

No WhatsApp test message or live private-data read by Peppy. Operator performs live functional/media smoke. **visually_verified:false; vision_verified:false; live_same_chat_reply_verified:false**. Actual-runtime165 tests and real gateway probes are the completed infrastructure acceptance, not proof of image interpretation or every live chat shape. Prior v1.2 backup retained; v1 c4c5e41 rollback artifacts also preserved.
