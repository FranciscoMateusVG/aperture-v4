#!/usr/bin/env node
// aperture-mcp — stdio MCP server giving an agent its Aperture tools.
//
// Tools: send_message(to, body), list_agents(), BEADS tasks (create_task,
// list_tasks, show_task, claim_task, update_task, close_task), and v3's recall
// memory (recall, recall_full).
// Everything goes to the hub over HTTP (POST /messages, POST /beads/:op), so
// this never competes with the agent's inbox socket, and only the hub runs bd.
//
// Usage: aperture-mcp --agent <name> [--hub http://127.0.0.1:4518]
// Env:   APERTURE_AGENT, APERTURE_HUB_HTTP
// Needs Node 22+. No dependencies.

import { createInterface } from "node:readline";

const args = parseArgs(process.argv.slice(2));
const agent = args.agent ?? process.env.APERTURE_AGENT;
const hub = (args.hub ?? process.env.APERTURE_HUB_HTTP ?? "http://127.0.0.1:4518").replace(/\/$/, "");

if (!agent) {
  process.stderr.write("aperture-mcp: --agent <name> (or APERTURE_AGENT) is required\n");
  process.exit(2);
}

const TOOLS = [
  {
    name: "send_message",
    description:
      "Send a message to another Aperture agent. It is stored and delivered even if they are offline.",
    inputSchema: {
      type: "object",
      properties: {
        to: { type: "string", description: "Recipient agent name, e.g. wheatley" },
        body: { type: "string", description: "Message text" },
      },
      required: ["to", "body"],
    },
  },
  {
    name: "list_agents",
    description: "List the Aperture agents that are connected right now.",
    inputSchema: { type: "object", properties: {} },
  },
  {
    name: "create_task",
    description: "File a new BEADS task.",
    inputSchema: {
      type: "object",
      properties: {
        title: { type: "string" },
        description: { type: "string" },
        priority: { type: "integer", minimum: 0, maximum: 4, description: "0 = highest, default 2" },
        labels: { type: "array", items: { type: "string" }, description: "e.g. project:aperture" },
        assignee: { type: "string", description: "agent name" },
        acceptance: { type: "string", description: "what done means" },
      },
      required: ["title"],
    },
  },
  {
    name: "list_tasks",
    description: "List BEADS tasks (summary fields). ready=true lists open, unblocked tasks.",
    inputSchema: {
      type: "object",
      properties: {
        ready: { type: "boolean" },
        status: { type: "string", enum: ["open", "in_progress", "blocked", "closed"] },
        assignee: { type: "string" },
        label: { type: "string" },
        limit: { type: "integer", minimum: 1, maximum: 200 },
      },
    },
  },
  {
    name: "show_task",
    description: "Show one BEADS task in full.",
    inputSchema: { type: "object", properties: { id: { type: "string" } }, required: ["id"] },
  },
  {
    name: "claim_task",
    description: "Take a task: sets it in_progress and assigns it to you.",
    inputSchema: { type: "object", properties: { id: { type: "string" } }, required: ["id"] },
  },
  {
    name: "update_task",
    description: "Update a task: status, assignee, append a progress note, add labels.",
    inputSchema: {
      type: "object",
      properties: {
        id: { type: "string" },
        status: { type: "string", enum: ["open", "in_progress", "blocked"] },
        assignee: { type: "string" },
        notes: { type: "string", description: "appended to the task's notes" },
        add_labels: { type: "array", items: { type: "string" } },
      },
      required: ["id"],
    },
  },
  {
    name: "close_task",
    description: "Close a task with a short reason.",
    inputSchema: {
      type: "object",
      properties: { id: { type: "string" }, reason: { type: "string" } },
      required: ["id", "reason"],
    },
  },
  {
    name: "recall",
    description:
      "Search the team's banked lessons and decisions from earlier work (v3 memory). Returns keys and one-line gists; use recall_full for the text.",
    inputSchema: {
      type: "object",
      properties: {
        query: { type: "string", description: "words or a memory key" },
        k: { type: "integer", minimum: 1, maximum: 10 },
      },
      required: ["query"],
    },
  },
  {
    name: "recall_full",
    description: "Read one banked memory in full, by key (from recall).",
    inputSchema: { type: "object", properties: { key: { type: "string" } }, required: ["key"] },
  },
];

const RECALL_PATHS = { recall: "/recall", recall_full: "/recall/full" };

const BEADS_OPS = {
  create_task: "create",
  list_tasks: "list",
  show_task: "show",
  claim_task: "claim",
  update_task: "update",
  close_task: "close",
};

const rl = createInterface({ input: process.stdin });
let pending = 0;
let stdinClosed = false;

rl.on("line", async (line) => {
  if (!line.trim()) return;
  let req;
  try {
    req = JSON.parse(line);
  } catch {
    return reply({ jsonrpc: "2.0", id: null, error: { code: -32700, message: "Parse error" } });
  }
  if (req.id === undefined) return; // notification (e.g. notifications/initialized)

  pending += 1;
  try {
    reply({ jsonrpc: "2.0", id: req.id, result: await handle(req.method, req.params ?? {}) });
  } catch (err) {
    reply({ jsonrpc: "2.0", id: req.id, error: { code: err.code ?? -32603, message: err.message } });
  } finally {
    pending -= 1;
    if (stdinClosed && pending === 0) process.exit(0);
  }
});
// Client closed stdin: finish in-flight calls, then exit.
rl.on("close", () => {
  stdinClosed = true;
  if (pending === 0) process.exit(0);
});

async function handle(method, params) {
  switch (method) {
    case "initialize":
      return {
        protocolVersion: params.protocolVersion ?? "2025-06-18",
        capabilities: { tools: {} },
        serverInfo: { name: "aperture", version: "4.0.0-dev" },
      };
    case "ping":
      return {};
    case "tools/list":
      return { tools: TOOLS };
    case "tools/call":
      return callTool(params.name, params.arguments ?? {});
    default:
      throw Object.assign(new Error(`Method not found: ${method}`), { code: -32601 });
  }
}

async function callTool(name, input) {
  try {
    if (name === "send_message") {
      if (typeof input.to !== "string" || typeof input.body !== "string") {
        return toolError("send_message needs string `to` and `body`");
      }
      const res = await fetch(`${hub}/messages`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ from: agent, to: input.to, body: input.body }),
      });
      if (!res.ok) return toolError(`hub returned ${res.status}: ${await res.text()}`);
      const { id, status } = await res.json();
      const note = status === "queued" ? " (recipient offline; delivered when they connect)" : "";
      return toolText(`Message #${id} to ${input.to}: ${status}${note}`);
    }
    if (name === "list_agents") {
      const res = await fetch(`${hub}/agents`);
      if (!res.ok) return toolError(`hub returned ${res.status}`);
      const { agents } = await res.json();
      return toolText(agents.length ? `Connected: ${agents.join(", ")}` : "No agents connected");
    }
    if (RECALL_PATHS[name]) {
      const res = await fetch(`${hub}${RECALL_PATHS[name]}`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ ...input, from: agent }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) return toolError(data.error ?? `hub returned ${res.status}`);
      return toolText(JSON.stringify(data.result));
    }
    if (BEADS_OPS[name]) {
      const res = await fetch(`${hub}/beads/${BEADS_OPS[name]}`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ ...input, from: agent }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) return toolError(data.error ?? `hub returned ${res.status}`);
      return toolText(JSON.stringify(data.result));
    }
    return toolError(`Unknown tool: ${name}`);
  } catch (err) {
    return toolError(`Aperture hub unreachable at ${hub}: ${err.message}`);
  }
}

function toolText(text) {
  return { content: [{ type: "text", text }] };
}

function toolError(text) {
  return { content: [{ type: "text", text }], isError: true };
}

function reply(msg) {
  process.stdout.write(JSON.stringify(msg) + "\n");
}

function parseArgs(argv) {
  const out = {};
  for (let i = 0; i < argv.length; i++) {
    if (argv[i].startsWith("--")) out[argv[i].slice(2)] = argv[i + 1], i++;
  }
  return out;
}
