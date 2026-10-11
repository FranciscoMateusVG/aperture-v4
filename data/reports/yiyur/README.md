# @hermes audio rollout — aperture-yiyur

Approved50e5037b560ce3f12b8df00ed0574d5f7c47ac5d, operator standing approval/GLaDOS2099,2103,2105. 2026-10-11 UTC.

- Full runtime diff5 modules/review read. Mini gateway Node25.9.0; isolated suite205/205PASS,0fail/skip,10335.5ms; OPENAI_API_KEY unset during tests, only loopback STT. Temporary directory removed.
- OFF/quiesce:23done+2failed claims,0effects,integrityOK. Protected0600 backups:
  - ~/.openclaw/openclaw.json.pre-yiyur-on-20261011-161741Z
  - ~/.openclaw/openclaw.json.pre-yiyur-20261011-161757Z
  - ~/.openclaw/service-env/ai.openclaw.gateway.env.pre-yiyur-20261011-161757Z
  - ~/openclaw-migration-backups/hermes-yiyur-src-20261011-161757Z.tgz (30133B)
  - ~/openclaw-migration-backups/hermes-yiyur-state-20261011-161757Z.tgz (4191B)
- Prior four files match7295b41; installed five modules incl new audio.mjs, hashes exact (source-hashes.json).
- Runtime-only key reference (gateway-reference.example.env): reads ONLY OPENAI_API_KEY from existing private MCP .env via Node parseEnv. No key copied into any new file, plist, argv, report or logs. Existing wrapper env0600. Missing source/key tests prove startup succeeds with key unset; synthetic success test proves selective load.
- Initial daemon restart regenerated env and dropped reference; detected by actual process key-presence check. Reported2104, not called success. Reapplied reference with approval2105; launchctl kickstart preserved it.
- Final OFF probes: tool7468ms,none2219ms PASS, exact effective25/1tools; abort twice no_tool_call but inflight0, settles150/103ms afterabort (standing exception1783). Probe transcripts cleaned by bounded session-id rule; no codex-home.
- ON2026-10-11T16:23:13.433Z, pid92500; actual gateway environment key_present=true, reference retained,zeroSERVICE_DOWN.
- No WhatsApp send or real transcription call by Peppy. Live Android/iOS voice-note acceptance belongs to operator; audio_provider_verified:false; visually_verified:false.

## TEMPORARY operational warning

DO NOT use `openclaw daemon restart` or reinstall until the durable wrapper is registered. These regenerate service-env/ai.openclaw.gateway.env and silently drop its runtime reference. Use `launchctl kickstart -k gui/$(id -u)/ai.openclaw.gateway` in an approved window. Gateway depends on existing ~/projects/mcp-for-claude/.env (private0600,regularfile,owner), Node25 parseEnv and key presence; absent/malformed source must never prevent startup.

## Generator diagnosis / durable proposal

Installed OpenClaw2026.6.34 `dist/launchd-D4SeRioL.js:401–462`: buildLaunchAgentEnvironmentFile creates exports; prepareLaunchAgentProgramArguments rewrites generated env+wrapper. Its own overwrite warning recommends `gateway install --wrapper <path>` or OPENCLAW_WRAPPER. `dist/program-args-wm2fMKhk.js` validates executable path and prepends custom wrapper to args. Global dotenv loader also reads ~/.openclaw/.env and ~/.config/openclaw/gateway.env, but copying a credential there would duplicate it at rest.

GLaDOS2110 approved dedicated private wrapper with same reference, native registration, restart/reinstall retention tests and rollback. Execute AFTER1074; task remains open for this durable gate. No vendor patch.
