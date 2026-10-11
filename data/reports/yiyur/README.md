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

## Durable wrapper acceptance (approval #2110)

The temporary warning is resolved. Never edit the generated service-env file for custom startup behaviour.

- Dedicated wrapper `~/.openclaw/bin/hermes-gateway-wrapper.sh`, directory/script 0700. Versioned code-only copy accompanies this report. It selectively reads the key at runtime and execs Node **25.9.0** plus the existing OpenClaw entrypoint. No vendor patch, no shell rc sourcing, no copied key at rest.
- Native `--wrapper` **replaces** the executable, receiving `gateway --port 18789`, not Node+CLI. The first OFF install exposed exit127; readback caught this and the wrapper was corrected before any ON acceptance. Real-boundary tests now prove missing file, missing key, insecure source, selective read, Node version and exact argument forwarding; all PASS.
- Registered using native `gateway install --force --runtime node --wrapper <private-path> --json`, invoked with explicit Node25 from a shell without OPENAI_API_KEY. The installer persists OPENCLAW_WRAPPER and preserves it through later installs.
- **Plain `daemon restart`** retained key presence (PID95625). **`gateway install --force --runtime node` without repeating --wrapper** also retained it (PID95741). Both exit0; registered custom wrapper verified in plist, generated env has no OPENAI_API_KEY assignment. In-memory comparison against the source value proved it is absent from wrapper, plist and generated env. Only boolean evidence emitted.
- Native reinstall changed only plist ProgramArguments (added the custom wrapper in place of Node+CLI). Existing service environment is otherwise natively managed.

### Operation / dependency

Use the installed CLI with `/opt/homebrew/opt/node/bin/node` and entrypoint `$HOME/.local/share/fnm/node-versions/v22.22.2/installation/lib/node_modules/openclaw/dist/index.js`. Approved daemon restart and native reinstall are now safe for key retention. The wrapper pins those existing paths; re-check the wrapper if OpenClaw or Node is relocated/upgraded.

The source remains the existing private `~/projects/mcp-for-claude/.env` (regular file, owner, no group/other permissions, bounded size). Missing/malformed/insecure source or absent key unsets the key but does not prevent the gateway starting; audio code reports its specific unavailable notice. Never source the whole MCP env or run the installer through the key-loading wrapper.

### Backups / rollback

Protected 0600 backups with suffix `.pre-yiyur-wrapper-20261011-164330Z` exist alongside:
- `~/.openclaw/openclaw.json` (ON before the wrapper window)
- `~/Library/LaunchAgents/ai.openclaw.gateway.plist`
- `~/.openclaw/service-env/ai.openclaw.gateway.env`
- `~/.openclaw/service-env/ai.openclaw.gateway-env-wrapper.sh`

If rollback is authorized: disable/quiesce Hermes first; `launchctl bootout gui/$(id -u)/ai.openclaw.gateway`; restore those exact plist/env/generated-wrapper backups (preserve permissions), restore the approved config only after quiescence, and `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/ai.openclaw.gateway.plist`. Verify key presence, pins, probes and ON. That restores the previous audio runtime with the **temporary** env reference; therefore use kickstart only until a durable wrapper is restored. Do not run daemon reinstall/restart on that rolled-back temporary setup. Do not overwrite the ledger or auth stores. Prior code rollback remains the source archive listed above.

### Generator diagnosis

OpenClaw2026.6.34 `dist/launchd-D4SeRioL.js:401–462` regenerates env+wrapper. `program-args-wm2fMKhk.js:120–123` defines replacement executable semantics; `install-CH6MwJlA.js:21–53,130–138` preserves OPENCLAW_WRAPPER from the existing service. This is why native registration survives both operations without storing a credential.

### Final acceptance

- After durable install/reinstall: both harness pins true. Tool PASS 7065ms (admitted1/after1/full context; exact25 tools), none PASS2767ms (exact1 tool), abort PASS6062ms/settled2061ms/inflight0. No flaky exception needed on this final cycle. Probe transcripts removed by bounded per-probe UUID; no new codex-home.
- Enabled and used **native daemon restart again**: exit0, ON **2026-10-11T16:47:18.527Z**, PID95991, actual process key_present=true, gateway health OK, zero SERVICE_DOWN since start. All five runtime hashes still match 50e5037. No key found in gateway.log (in-memory boolean-only check).
- No real transcription/provider call or WhatsApp message by Peppy. The operator still owns the live voice-note smoke. `audio_provider_verified:false`, `visually_verified:false`.
