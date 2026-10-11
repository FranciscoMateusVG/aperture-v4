#!/bin/sh
# aperture-yiyur: runtime-only credential reference; never enable shell tracing.
set -eu

# aperture-yiyur: runtime-only reference; missing source/key must not block startup.
OPENAI_API_KEY="$(/opt/homebrew/opt/node/bin/node --input-type=module -e 'import{readFileSync,lstatSync}from"node:fs";import{parseEnv}from"node:util";try{const p=process.env.HOME+"/projects/mcp-for-claude/.env",s=lstatSync(p);if(s.isFile()&&!s.isSymbolicLink()&&(s.mode&63)===0&&s.uid===process.getuid()&&s.size<1048576){const k=parseEnv(readFileSync(p,"utf8")).OPENAI_API_KEY;if(typeof k==="string"&&k.trim()&&!/[\r\n]/.test(k))process.stdout.write(k)}}catch{}' 2>/dev/null || :)"
if [ -n "$OPENAI_API_KEY" ]; then export OPENAI_API_KEY; else unset OPENAI_API_KEY; fi

exec /opt/homebrew/opt/node/bin/node "$HOME/.local/share/fnm/node-versions/v22.22.2/installation/lib/node_modules/openclaw/dist/index.js" "$@"
