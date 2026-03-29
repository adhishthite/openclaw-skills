#!/usr/bin/env bash
# test-mcp.sh — Test MCP client connectivity and basic functionality
# Tests Context7 endpoint: initialize handshake, resolve, and docs query
# Prints PASS/FAIL for each step

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MCP_CALL="$SCRIPT_DIR/mcp-call.sh"
CONTEXT7_URL="https://mcp.context7.com/mcp"

PASS=0
FAIL=0

pass() { echo "  ✅ PASS: $1"; ((PASS++)) || true; }
fail() { echo "  ❌ FAIL: $1"; ((FAIL++)) || true; }

# ── Hash function (same as mcp-call.sh) ──────────────────────────────────────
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
    printf '%s' "$input" | cksum | cut -d' ' -f1
  fi
}

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   MCP Client — Connectivity Test Suite   ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# ── Test 1: Dependencies ──────────────────────────────────────────────────────
echo "▶ Test 1: Dependencies"
if command -v curl &>/dev/null; then pass "curl is available"; else fail "curl not found"; fi
if command -v jq &>/dev/null; then pass "jq is available"; else fail "jq not found"; fi
echo ""

# ── Test 2: Network connectivity ──────────────────────────────────────────────
echo "▶ Test 2: Network connectivity to mcp.context7.com"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 10 "https://mcp.context7.com/" 2>/dev/null || echo "000")
if [[ "$HTTP_CODE" != "000" ]]; then
  pass "Reached mcp.context7.com (HTTP $HTTP_CODE)"
else
  fail "Cannot reach mcp.context7.com — check network"
fi
echo ""

# ── Test 3: MCP Initialize handshake ─────────────────────────────────────────
echo "▶ Test 3: MCP Initialize handshake"

# Clear cached session to force a fresh init
URL_HASH=$(url_hash "$CONTEXT7_URL")
SESSION_CACHE="/tmp/mcp-session-${URL_HASH}.txt"
rm -f "$SESSION_CACHE" 2>/dev/null || true

HEADERS_FILE=$(mktemp /tmp/mcp-test-headers-XXXXXX.txt)
INIT_RESPONSE=$(curl -s \
  -X POST "$CONTEXT7_URL" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -D "$HEADERS_FILE" \
  --connect-timeout 15 \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "initialize",
    "params": {
      "protocolVersion": "2025-03-26",
      "capabilities": {},
      "clientInfo": {"name": "openclaw-mcp-client", "version": "1.0.0"}
    }
  }' 2>&1) || INIT_RESPONSE=""
rm -f "$HEADERS_FILE"

if echo "$INIT_RESPONSE" | grep -q '"result"'; then
  SERVER_NAME=$(echo "$INIT_RESPONSE" | jq -r '.result.serverInfo.name // "unknown"' 2>/dev/null || echo "unknown")
  SERVER_VER=$(echo "$INIT_RESPONSE" | jq -r '.result.serverInfo.version // "?"' 2>/dev/null || echo "?")
  pass "Initialize OK — server: $SERVER_NAME v$SERVER_VER"
else
  fail "Initialize did not return expected result"
  echo "    Response: $(echo "$INIT_RESPONSE" | head -3)"
fi
echo ""

# ── Test 4: resolve-library-id via mcp-call.sh ───────────────────────────────
echo "▶ Test 4: resolve-library-id (via mcp-call.sh)"
RESOLVE_RESULT=$("$MCP_CALL" "$CONTEXT7_URL" "resolve-library-id" \
  '{"libraryName":"react","query":"react hooks and components"}' 2>&1) || RESOLVE_RESULT=""

if [[ -n "$RESOLVE_RESULT" ]] && ! echo "$RESOLVE_RESULT" | grep -qi "^error\|^mcp"; then
  FIRST_LINE=$(echo "$RESOLVE_RESULT" | grep -m1 "Context7-compatible library ID" || echo "$RESOLVE_RESULT" | head -1)
  pass "resolve-library-id returned content"
  echo "    Found: $FIRST_LINE"
else
  fail "resolve-library-id failed or returned empty"
  [[ -n "$RESOLVE_RESULT" ]] && echo "    Output: $(echo "$RESOLVE_RESULT" | head -3)"
fi
echo ""

# ── Test 5: query-docs via mcp-call.sh ───────────────────────────────────────
echo "▶ Test 5: query-docs (via mcp-call.sh)"
DOCS_RESULT=$("$MCP_CALL" "$CONTEXT7_URL" "query-docs" \
  '{"libraryId":"/websites/react_dev","query":"useState hook examples"}' 2>&1) || DOCS_RESULT=""

if [[ -n "$DOCS_RESULT" ]] && ! echo "$DOCS_RESULT" | grep -qi "^error\|^mcp\|^tool error"; then
  CHAR_COUNT=${#DOCS_RESULT}
  pass "query-docs returned content ($CHAR_COUNT chars)"
  echo "    Preview: $(echo "$DOCS_RESULT" | head -1)"
else
  fail "query-docs failed or returned empty"
  [[ -n "$DOCS_RESULT" ]] && echo "    Output: $(echo "$DOCS_RESULT" | head -3)"
fi
echo ""

# ── Test 6: context7-resolve.sh wrapper ──────────────────────────────────────
echo "▶ Test 6: context7-resolve.sh convenience wrapper"
WRAPPER_RESULT=$("$SCRIPT_DIR/context7-resolve.sh" "tailwindcss" 2>/dev/null) || WRAPPER_RESULT=""
if [[ -n "$WRAPPER_RESULT" ]] && echo "$WRAPPER_RESULT" | grep -q "Context7-compatible"; then
  pass "context7-resolve.sh wrapper works"
else
  fail "context7-resolve.sh wrapper failed"
fi
echo ""

# ── Summary ───────────────────────────────────────────────────────────────────
echo "──────────────────────────────────────────────"
TOTAL=$(( PASS + FAIL ))
echo "Results: $PASS/$TOTAL passed"
if [[ $FAIL -eq 0 ]]; then
  echo "🎉 All tests PASSED — MCP client is working!"
  exit 0
else
  echo "⚠️  $FAIL test(s) FAILED — see output above for details."
  exit 1
fi
