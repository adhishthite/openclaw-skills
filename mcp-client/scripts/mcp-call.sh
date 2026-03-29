#!/usr/bin/env bash
# mcp-call.sh — Generic MCP JSON-RPC caller (streamable-http transport)
# Usage: mcp-call.sh <server-url> <tool-name> <args-json>
# Example: mcp-call.sh https://mcp.context7.com/mcp resolve-library-id \
#            '{"query":"react hooks","libraryName":"react"}'
#
# Handles: optional initialize (session ID) → tools/call
# Parses both plain-JSON and SSE (text/event-stream) responses
# Caches session IDs in /tmp/mcp-session-<hash>.txt for 5 minutes
# Falls back to sessionless calls if server doesn't provide a session ID.

set -euo pipefail

# ── Args ──────────────────────────────────────────────────────────────────────
if [[ $# -lt 3 ]]; then
  echo "Usage: mcp-call.sh <server-url> <tool-name> <args-json>" >&2
  echo "Example: mcp-call.sh https://mcp.context7.com/mcp resolve-library-id '{\"query\":\"react hooks\",\"libraryName\":\"react\"}'" >&2
  exit 1
fi

SERVER_URL="$1"
TOOL_NAME="$2"
ARGS_JSON="$3"

# ── Dependencies ──────────────────────────────────────────────────────────────
for cmd in curl jq; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "Error: '$cmd' is required but not installed." >&2
    exit 1
  fi
done

# ── Hash function (cross-platform) ────────────────────────────────────────────
url_hash() {
  local input="$1"
  if command -v shasum &>/dev/null; then
    printf '%s' "$input" | shasum | cut -d' ' -f1
  elif command -v md5sum &>/dev/null; then
    printf '%s' "$input" | md5sum | cut -d' ' -f1
  elif command -v md5 &>/dev/null; then
    printf '%s' "$input" | md5
  elif command -v openssl &>/dev/null; then
    printf '%s' "$input" | openssl dgst -sha1 | awk '{print $NF}'
  else
    # Last resort: use cksum (always available on POSIX)
    printf '%s' "$input" | cksum | cut -d' ' -f1
  fi
}

# ── Session cache ─────────────────────────────────────────────────────────────
URL_HASH=$(url_hash "$SERVER_URL")
SESSION_CACHE="/tmp/mcp-session-${URL_HASH}.txt"
SESSION_MAX_AGE=300  # 5 minutes in seconds

SESSION_ID=""

# Check if we have a valid cached session
if [[ -f "$SESSION_CACHE" ]]; then
  CACHE_AGE=$(( $(date +%s) - $(stat -f %m "$SESSION_CACHE" 2>/dev/null || stat -c %Y "$SESSION_CACHE" 2>/dev/null || echo 0) ))
  if [[ $CACHE_AGE -lt $SESSION_MAX_AGE ]]; then
    CACHED=$(cat "$SESSION_CACHE")
    # "NONE" means server is stateless (no session ID), still valid cache
    if [[ "$CACHED" != "NONE" ]]; then
      SESSION_ID="$CACHED"
    fi
  fi
fi

# ── SSE parser ────────────────────────────────────────────────────────────────
# Extracts JSON from SSE "data: {...}" lines or plain JSON
parse_response() {
  local raw="$1"
  if echo "$raw" | grep -q '^data:'; then
    # SSE format: extract data lines, skip empty/ping lines, take last valid JSON
    echo "$raw" | grep '^data:' | sed 's/^data: *//' | grep -v '^\s*$' | grep -v '^\[DONE\]' | tail -1
  else
    # Plain JSON (strip carriage returns and blank lines)
    echo "$raw" | tr -d '\r' | grep -v '^[[:space:]]*$' | head -1
  fi
}

# ── Initialize if no cache entry at all ──────────────────────────────────────
if [[ ! -f "$SESSION_CACHE" ]] || \
   [[ $(( $(date +%s) - $(stat -f %m "$SESSION_CACHE" 2>/dev/null || stat -c %Y "$SESSION_CACHE" 2>/dev/null || echo 0) )) -ge $SESSION_MAX_AGE ]]; then

  HEADERS_FILE=$(mktemp /tmp/mcp-headers-XXXXXX.txt)
  trap 'rm -f "$HEADERS_FILE"' EXIT

  INIT_BODY='{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {
      "protocolVersion": "2025-03-26",
      "capabilities": {},
      "clientInfo": {
        "name": "openclaw-mcp-client",
        "version": "1.0.0"
      }
    }
  }'

  INIT_RESPONSE=$(curl -s \
    -X POST "$SERVER_URL" \
    -H "Content-Type: application/json" \
    -H "Accept: application/json, text/event-stream" \
    -D "$HEADERS_FILE" \
    --connect-timeout 15 \
    -d "$INIT_BODY" 2>&1) || {
    echo "Error: Failed to connect to $SERVER_URL" >&2
    exit 1
  }

  # Check for a valid JSON-RPC result (server is reachable)
  INIT_PARSED=$(parse_response "$INIT_RESPONSE")
  if ! echo "$INIT_PARSED" | jq -e '.result' &>/dev/null; then
    echo "Error: Invalid initialize response from $SERVER_URL" >&2
    echo "Response: $INIT_RESPONSE" >&2
    exit 1
  fi

  # Extract session ID from response headers (optional — some servers are stateless)
  SESSION_ID=$(grep -i 'mcp-session-id:' "$HEADERS_FILE" \
    | sed 's/[Mm][Cc][Pp]-[Ss][Ee][Ss][Ss][Ii][Oo][Nn]-[Ii][Dd]: *//' \
    | tr -d '\r\n' || true)

  if [[ -n "$SESSION_ID" ]]; then
    echo "$SESSION_ID" > "$SESSION_CACHE"
    # Send initialized notification
    curl -s \
      -X POST "$SERVER_URL" \
      -H "Content-Type: application/json" \
      -H "Accept: application/json, text/event-stream" \
      -H "Mcp-Session-Id: $SESSION_ID" \
      -d '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
      -o /dev/null 2>&1 || true
  else
    # Stateless server — cache "NONE" so we don't re-init on every call
    echo "NONE" > "$SESSION_CACHE"
    SESSION_ID=""
  fi
fi

# ── Build tool call request ───────────────────────────────────────────────────
TOOL_REQUEST=$(jq -n \
  --arg tool "$TOOL_NAME" \
  --argjson args "$ARGS_JSON" \
  '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": $tool,
      "arguments": $args
    }
  }')

# ── Call the tool (with or without session ID) ────────────────────────────────
if [[ -n "$SESSION_ID" ]]; then
  TOOL_RESPONSE=$(curl -s \
    -X POST "$SERVER_URL" \
    -H "Content-Type: application/json" \
    -H "Accept: application/json, text/event-stream" \
    -H "Mcp-Session-Id: $SESSION_ID" \
    --connect-timeout 30 \
    -d "$TOOL_REQUEST" 2>&1) || {
    echo "Error: Tool call request failed." >&2; rm -f "$SESSION_CACHE"; exit 1
  }
else
  TOOL_RESPONSE=$(curl -s \
    -X POST "$SERVER_URL" \
    -H "Content-Type: application/json" \
    -H "Accept: application/json, text/event-stream" \
    --connect-timeout 30 \
    -d "$TOOL_REQUEST" 2>&1) || {
    echo "Error: Tool call request failed." >&2; exit 1
  }
fi

# ── Parse and output result ───────────────────────────────────────────────────
PARSED=$(parse_response "$TOOL_RESPONSE")

if [[ -z "$PARSED" ]]; then
  echo "Error: Empty response from server." >&2
  echo "Raw: $TOOL_RESPONSE" >&2
  exit 1
fi

# Check for JSON-RPC level errors
RPC_ERROR=$(echo "$PARSED" | jq -r '.error.message // empty' 2>/dev/null || true)
if [[ -n "$RPC_ERROR" ]]; then
  echo "MCP RPC Error: $RPC_ERROR" >&2
  exit 1
fi

# Check for tool-level errors (isError: true in result)
IS_ERROR=$(echo "$PARSED" | jq -r '.result.isError // false' 2>/dev/null || true)
CONTENT_TEXT=$(echo "$PARSED" | jq -r '.result.content[]?.text // empty' 2>/dev/null || true)

if [[ "$IS_ERROR" == "true" ]]; then
  echo "Tool Error: $CONTENT_TEXT" >&2
  exit 1
fi

if [[ -n "$CONTENT_TEXT" ]]; then
  echo "$CONTENT_TEXT"
else
  # Fallback: print the full result JSON
  echo "$PARSED" | jq '.result // .'
fi
