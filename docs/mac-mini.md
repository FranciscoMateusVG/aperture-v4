# Aperture no Mac mini

1. O mini fica ligado e roda os agentes mesmo com o notebook fechado.
2. Você abre o mesmo painel pelo Tailscale no notebook ou no celular.
3. Só a sua conta entra pela rede. Nada fica aberto ao público.
4. Primeiro mudamos o servidor e testamos o chat nos dois aparelhos.
5. Na primeira etapa, os avisos só funcionam com o painel aberto.
6. Depois, o celular avisa com o painel fechado. Toque para abrir a conversa.
7. No próprio chat, você envia e baixa PDF, ZIP, imagens e Markdown.
8. Os agentes anexam a entrega em vez de dizer “deixei em Downloads”.
9. Você precisa autorizar os acessos no mini e ativar os avisos no celular.
10. Se algo falhar, conferimos os dados novos antes de voltar ao notebook.

## Decision and releases

**Design only · aperture-az5c5 · base 2257c0e.** GLaDOS reviews; Francisco approves before implementation and separately authorizes the outage. GLaDOS assigns the UI/hub builder; Peppy owns host readiness. Checks below are **pending**, not deployment claims.

1. **Move first**, provided both devices can already open, send and read chat at cutover. Ship the opt-in UI boundary before migrating. Keep existing image input. Until files ship, Francisco can pull an agreed artifact from the mini over SSH on the notebook; no automatic Downloads or clipboard sync.
2. **Phone layout and closed-page push**, immediately after, independently releasable. Push needs the final HTTPS origin, not a temporary install.
3. **Two-way files**, independently of push; can build alongside step 2. The move is not phone acceptance. All three are required.

One hub, one writable state. No active replica, public sharing, browser terminal or standalone push service. A tunnel to the whole hub exposes agent controls; syncing home directories copies machine-specific sessions and stale worktrees.

## 1 · Remote boundary — hub builder

In `lib/aperture/application.ex`, keep `Web.Front` + `Hub.LocalOnly` on **127.0.0.1:4518** unchanged. Add a second, disabled-by-default Bandit child (distinct child ID), **127.0.0.1:4519** proposed. Peppy maps only `https://<mini-tailnet-FQDN>:443` to 4519 with persistent [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve), never Funnel. Verify ports free; preserve 3006–3008. Restrict effective grants to Francisco for this service, including any broader rules.

- Before any routing or upgrade require exact configured Host and one matching Serve-injected `Tailscale-User-Login`; reject missing/duplicate identity. Require exact HTTPS Origin when supplied and always on WebSocket. Add that origin alone to Phoenix's existing `check_origin` list (`config/config.exs`); preserve CSRF, use secure remote cookies. Verify real forwarded Host and upgrade headers, not guessed proxy defaults.
- Allow GET /, assets, icons, manifest, service worker, offline page and /live/websocket via `Web.Endpoint`; dedicated authenticated GET handlers for /health (offline retry) and /uploads/:id. Deny everything else; **no fallback** to `Hub.Endpoint` (`web/front.ex:20–28`). LiveView still grants operator powers including restart and dissolve.
- **Proof:** real HTTPS + WS from both devices, old image and offline recovery work. Another identity, spoofed login, wrong Host/Origin, missing WS Origin, /inbox, /messages and /beads/* fail. Verify both listeners loopback-only and agent MCP unchanged. Serve headers do not authenticate local processes: trust the entire host or stop.

**Residual risk: Hermes shares the macOS account.** Its allowlists limit tools, not OS access. At cutover Peppy compares the effective config with GLaDOS’s review: WhatsApp only calendar, email and balance; public agent only web search; Slack only the same single allowed user. Stop on drift. Francisco must explicitly accept the shared-account risk.

## Move runbook — stop on any failed check

| Owner and action | Proof before advancing |
|---|---|
| Peppy, **aperture-bk84y**, before any Aperture credentials or private copy: disable Incluir workflows, remove local runners, move alerts and PocketSoftware backups to the PocketSoftware server; retire Incluir backups. Keep Hermes, WAHA and OrbStack. | No local runner jobs or listeners, test alert and PocketSoftware restore, old schedules absent, retained services healthy. Francisco accepts remaining local trust, auto-login and FileVault-off risk or defers. |
| Peppy: reserve disk for restore, rollback snapshot, builds and log growth. Clone approved `FranciscoMateusVG/aperture-v4` main and needed projects under the mini user's home. Audit **each** repo and worktree, including data/worktrees. | Compare commit IDs, `git status --ignored`, worktree lists, stashes and unpushed branches. Preserve local changes, briefs and needed ignored files separately. Measure `df -h` after staging; no assumed Docker reclaim. |
| Peppy + Francisco: prepare tools and accounts below. Use [LaunchAgent runbook](../macos/launchd/README.md), not Dock or scripts/up.sh. | `bash macos/launchd/install.sh check --repo "$HOME/projects/aperture-v4"` passes. Check real logins separately. |
| Peppy: rehearse from consistent backups (never copy open DB files) into isolated paths with separate DB, tmux, ports and disposable credentials. Notebook stays authoritative. Inspect copied history offline; run only synthetic messages and tasks in the exercise. | Time restore and reversal; pass state checks below. Never run `mix aperture.up` on a live inbox copy: it launches all agents and unacked work can replay (`lib/mix/tasks/aperture.up.ex:14–23`, `codex/bridge.ex:343–352`). |
| GLaDOS + Francisco: schedule measured downtime. Freeze both clients, finish teams, save handoffs, drain pending agent deliveries, pause other writers. From an independent terminal disable **and** boot out notebook com.aperture.server; stop agent panes and source DB cleanly. | Check `launchctl print`, `tmux list-panes -a`, `lsof` for 4518/3307 and remaining writers. Keep Dock closed. No second owner. |
| Peppy: take final consistent snapshot, restore and verify before enabling clients. Start isolated Dolt first, then mini GUI LaunchAgent, then Serve. | Match launchd PID to 4518. Check /agents, real task read, both memories, authenticated agent replies and image delivery. /health alone returns 200 even for a blocked queue (`hub/endpoint.ex:228–234`). |
| GLaDOS + Francisco: tap Chat on each standing agent card on the phone, send marker, read reply on notebook, confirm unread clears on both. | With notebook shut repeat on cellular. Witness approved reboot through login, DB readiness, agent replies and Serve recovery. Confirm scheduled private Aperture backup and test restore separately from PocketSoftware. |

**State manifest (Peppy).** Keep a private, unchanged source snapshot. Compare before/after; recheck project deltas after freeze.

- SQLite consistent backup including WAL contents, data/uploads, agents.json and drained teams.json. Check integrity, message count/max ID, unacked IDs, archives and upload hashes. All 232 sampled attachment paths used the old home. Rebuild paths from validated upload IDs, keep historical text unchanged, verify old thumbnails and new files (`store.ex:120–124`, `chat.ex:149–155` under `lib/aperture/`).
- Once push is enabled, the encrypted Aperture backup must also include `~/.aperture/push/vapid.json` (0600; parent 0700). Restore it alongside the SQLite snapshot containing private subscriptions and pending sends. Verify the public key matches without printing the key file. Leave push disabled on rehearsal copies.
- Notebook `~/.aperture/.beads/embeddeddolt/beads_aperture` is authoritative, **not** the mini's existing wildcard :3307 server (`launchctl print` and `lsof -iTCP:3307`). Restore the stopped data root with compatible Dolt, private permissions and its own loopback port/service. Align bd metadata and both config port settings; keep auto-start off. Compare history, task IDs/status/dependencies and a rehearsal write/read. Retire or redirect notebook beads-galaxy; don't leave a stale task view.
- Restore `~/.aperture/{mempalace,run/memory-index.json}`, recreate the MCP venv, verify known non-secret lookups. Remap Claude project memory to the new encoded home. Regenerate data/run; use fresh threads and handoffs, not sockets, old Codex pointers or copied Keychains. Preserve existing mini ~/.codex and ~/.mempalace.

**Aperture backup (proposed; Francisco approval required).** Neither PocketSoftware nor the Hermes media backup covers this state. Peppy schedules a dedicated nightly encrypted snapshot of the manifest above via the existing rclone → OCI Object Storage route, in a separate private Aperture bucket. Use consistent database snapshots, not live file copies. Keep the recovery key off the mini. Before cutover restore a rehearsal snapshot from OCI in isolation and compare the manifest; after cutover verify the first nightly restore and alert if the latest successful upload is over 24 hours old.

**Manual access.** Francisco signs in to Tailscale on both clients, authorizes native Claude, Codex, GitHub/SSH and Keychain access on the mini. Peppy checks Node 22+, Mix/OTP, tmux, bd, RTK hooks, skills and MCP paths under `macos/launchd/server.sh:7–33` (includes ~/.local/bin, not shell profiles). Francisco signs into a dedicated mini Chrome profile, approves DevTools auto-connect and pairs the Codex extension/native host. Replace the notebook's absolute playwright-mini SSH wrapper with local Playwright. GLaDOS and Peppy each prove a harmless authenticated tab read after reboot; notebook-only sessions remain manual.

**Capacity gate (Peppy).** Notebook snapshot: ~2 GiB summed RSS for hub + three pane trees including MCP; not peak physical usage. Stage +1, +3, +4 members with real builds, Chrome and retained services. Compare Activity Monitor pressure, swap trend, disk and chat latency against standing-only baseline. Cap below sustained pressure, growing swap or missed replies. Check log growth; launchd does not rotate logs.

**Rollback (Peppy, authorized by Francisco).** Freeze, remove only the new Serve mapping, disable/boot out mini hub, stop panes and new DB, verify quiet. If unchanged, resume notebook DB then original LaunchAgent. Otherwise snapshot mini first, reverse-restore authoritative writes including uploads, paths, tasks, memories and repo changes to compatible code; compare manifest before restart. Reconcile external actions, never replay blindly. Repeat local acceptance. Leave both stopped if parity fails.

## 2 · Phone and push — UI/hub builder

At 390 px, `priv/static/app.css:17–30,80–85,153–156` leaves a crowded header and hides the conversation list and member details. Wrap header actions, hide terminal hint, add a conversation picker and expandable details. Fit chat to the visible keyboard area. **Francisco verifies** no horizontal scroll, Chat → switch agent → Older messages → type → Send → Close; Reset still requires confirmation. Reconnect after locking without duplicating sends. Agent-name focus selects mini tmux only.

**Rollout:** [Web Push](https://developer.mozilla.org/en-US/docs/Web/API/Push_API) is off unless both Serve and `APERTURE_PUSH_SUBJECT` are configured in the hub launch environment. GLaDOS and Francisco choose a public contact (`mailto:` or `https:`); providers see it. No default or personal-login fallback. The first enabled boot creates the VAPID identity above; invalid keys disable push rather than rotating it. Unset the contact and restart at an approved window to turn off sending. Without push, legacy alerts work only while the page is open.

**Sender:** the approved `web_push` version is pinned to 0.1.0. Before any upgrade, review its source and rerun the [RFC 8291 §5](https://www.rfc-editor.org/rfc/rfc8291#section-5) test. Use its encryption and signing functions, not the helper that logs provider responses. Allow HTTPS browser endpoints on web.push.apple.com, fcm.googleapis.com and updates.push.services.mozilla.com only. A supervised sender waits two seconds for visible chats to mark messages read, retries transient failures for up to 12 hours (provider TTL is the remaining time), and uses one provider topic and notification tag per message. No inbound callback or background browser polling.

1. Francisco installs the final origin ([iOS 16.4+ Home Screen](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/)), taps **Enable notifications** and grants permission. Subscribe via PushManager over authenticated LiveView; **Disable** unregisters just this device. Show denied state and settings guidance.
2. Store subscriptions and pending sends in SQLite privately, persist VAPID keys outside git. Allow only approved browser push endpoints over outbound HTTPS, no redirects. After agent → operator message commit enqueue once per device/message, skip already-read messages, retry transient errors with expiry, drop 404/410. Push failure never blocks chat.
3. Worker push calls showNotification with generic text, message tag and agent routing only. Suppress duplicate LiveView notices on subscribed devices. Reuse notificationclick → /?chat=agent. No file links or message content on lock screen.
4. **Proof:** close all pages, lock phone, send one marker → one alert → tap opens correct chat over Tailscale. Repeat with notebook open, permission denied, subscription disabled and network restored. No public callback.

## 3 · Files in either direction — UI/hub builder

The upload reserve is **5 GiB** by default. Set `APERTURE_UPLOAD_RESERVE_GIB` in the hub launch environment to override it. Reject file ingress if available space cannot be verified or staging and storage would encroach on that reserve. Text chat and existing downloads stay available.

- **Francisco → agent:** extend DashboardLive upload and `Chat.Uploads`. **+** selects PDF, ZIP, PNG/JPEG/WebP/GIF or Markdown (.md); keep image paste/drop. Show name, size, progress, remove and errors. **Send** accepts files alone. Switching chat cancels pending files. Give both harnesses trusted generated paths as text; filter `codex/bridge.ex:372` to images only for native image inputs.
- **Agent → Francisco:** extend `bin/aperture-mcp.mjs` send_message with optional files (basenames in that agent's private outbox, location provided at launch). Shim reads regular files only, rejects links/traversal and streams bytes to a local-only multipart handler, never a browser-supplied path. Bind sender to launcher identity, require standing sender → operator, keep Router team restriction. Return committed message ID. Update prompts: attach the deliverable, never point to Downloads.
- **Shared contract:** up to six files per message, 50 MiB per file (images 10 MiB), 150 MiB total in either direction. Stream uploads to private staging and downloads from disk; count actual bytes per file and batch, abort on overflow. Replace whole-file reads in `Chat.Uploads`. Validate content against type, UTF-8 text for Markdown; never extract ZIP or render Markdown/HTML. Store private random IDs, sanitized display name (add nullable column, legacy ID fallback), MIME and size. Stage whole batch before Store transaction; reject without partial message and clean failed staging. Fix inbound `chat.ex` to_message (currently discards attachments). No host paths in UI.
- **Download:** both directions show name, size and Download; keep image thumbnails. Resolve only IDs linked to operator messages. Require the UI gate on every remote fetch, force attachment with safe filename for downloads, nosniff and private no-store. No public URLs or service-worker file cache. Reset archives, never deletes. Refuse new uploads at the agreed free-space floor.
- **Proof:** seed one of each type, legacy image, mislabeled files and boundary fixtures. Accept six 25 MiB PDFs or three 50 MiB ZIPs; reject seven small files or any file, image or batch exceeding its cap by one byte. Exercise real MCP → Store → LiveView and reverse for Claude/Codex. Francisco saves to phone Files and notebook, compares hashes after reload. Reject team send, invalid batch, symlink, wrong identity and unlinked ID. Cover in `test/aperture/{clients,chat,codex_bridge,web/dashboard_live}_test.exs`; record device checks separately.
