# MCP Server Registry

Configured MCP servers for the `mcp-client` skill.
Add new servers here when integrating additional MCP endpoints.

---

## Context7

Live, version-accurate documentation for thousands of open-source libraries and
frameworks. No account or API key required. The server is **stateless** — no
session ID is returned; each request is independent.

| Field | Value |
|-------|-------|
| **Name** | Context7 |
| **URL** | `https://mcp.context7.com/mcp` |
| **Transport** | streamable-http |
| **Auth** | None (authless) |
| **Protocol** | JSON-RPC 2.0 / MCP 2025-03-26 |
| **Server version** | 2.1.1 |
| **Session model** | Stateless (no `mcp-session-id` header issued) |

### Available Tools

#### `resolve-library-id`

Resolves a library/package name to a Context7-compatible library ID.
**Call this first** before `query-docs` unless you already have an ID.

**Required arguments:**

```json
{
  "libraryName": "string",   // Library name to search for (e.g. "react", "tailwindcss")
  "query": "string"          // Task context — used to rank results by relevance
}
```

> **Note:** Both fields are required by the API. If you have no specific query
> context, pass the library name as the query too.

**Returns:** Ranked list of matching libraries. Each entry includes:
- `Context7-compatible library ID` (e.g. `/websites/react_dev`)
- Name, description, code snippet count, source reputation, benchmark score

**Convenience script:**
```bash
context7-resolve.sh "next.js"
context7-resolve.sh "react" "hooks and state management"
```

**Direct call via mcp-call.sh:**
```bash
mcp-call.sh https://mcp.context7.com/mcp resolve-library-id \
  '{"libraryName": "react", "query": "hooks and components"}'
```

---

#### `query-docs`

Fetches documentation, API references, and code examples for a library.
Always resolve the library ID first with `resolve-library-id`.

**Required arguments:**

```json
{
  "libraryId": "string",   // Context7-compatible ID from resolve-library-id
  "query": "string"        // Specific question or topic (be descriptive!)
}
```

> **Good queries:** `"How to set up JWT authentication in Express"`
> **Bad queries:** `"auth"` or `"hooks"`

**Returns:** Markdown-formatted documentation and code examples relevant to
the query.

**Convenience script:**
```bash
context7-docs.sh "/websites/react_dev" "useEffect cleanup function"
context7-docs.sh "/vercel/next.js" "app router server components"
```

**Direct call via mcp-call.sh:**
```bash
mcp-call.sh https://mcp.context7.com/mcp query-docs \
  '{"libraryId": "/websites/react_dev", "query": "useState with TypeScript"}'
```

---

### Common Library IDs

These IDs were verified against the live Context7 API. Always use
`context7-resolve.sh` to get the freshest/best-scored ID.

| Library | Context7 ID | Notes |
|---------|------------|-------|
| React (official docs) | `/websites/react_dev` | 2922 snippets, High reputation |
| React 18 | `/websites/18_react_dev` | 3921 snippets |
| Next.js | `/vercel/next.js` | Official Vercel repo |
| Vue.js | `/vuejs/vue` | — |
| Svelte | `/sveltejs/svelte` | — |
| Tailwind CSS | `/tailwindlabs/tailwindcss` | — |
| TypeScript | `/microsoft/typescript` | — |
| Express | `/expressjs/express` | — |
| FastAPI | `/tiangolo/fastapi` | — |
| Prisma | `/prisma/prisma` | — |
| Zod | `/colinhacks/zod` | — |

> **Tip:** Use version-pinned IDs like `/vercel/next.js/v14.3.0-canary.87` for
> exact version documentation.

---

## Adding New Servers

To register a new MCP server:

1. Test the endpoint manually:
   ```bash
   # Discover available tools
   curl -s -X POST "<url>" \
     -H "Content-Type: application/json" \
     -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | jq .
   ```
2. Note whether the server returns `mcp-session-id` (stateful) or not (stateless)
3. Add a section here documenting:
   - Name, URL, transport, auth method, session model
   - Each tool with its exact `inputSchema` (required fields!)
   - Verified library IDs or example calls
4. Create a convenience wrapper script in `scripts/` if the server is used
   frequently (e.g. `myserver-query.sh` wrapping `mcp-call.sh`)
