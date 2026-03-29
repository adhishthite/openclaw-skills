#!/usr/bin/env bash
# context7-resolve.sh — Resolve a library name to a Context7-compatible library ID
# Usage: context7-resolve.sh <library-name> [query-context]
# Example: context7-resolve.sh "next.js"
#          context7-resolve.sh "react" "hooks and state management"
#
# Both 'libraryName' and 'query' are required by the Context7 API.
# If query-context is omitted, libraryName is used as the query too.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MCP_CALL="$SCRIPT_DIR/mcp-call.sh"
CONTEXT7_URL="https://mcp.context7.com/mcp"

if [[ $# -lt 1 ]]; then
  echo "Usage: context7-resolve.sh <library-name> [query-context]" >&2
  echo "Example: context7-resolve.sh \"next.js\"" >&2
  echo "         context7-resolve.sh \"react\" \"hooks and state management\"" >&2
  exit 1
fi

LIBRARY_NAME="$1"
QUERY="${2:-$LIBRARY_NAME}"

echo "🔍 Resolving library: $LIBRARY_NAME" >&2

ARGS=$(jq -n \
  --arg lib "$LIBRARY_NAME" \
  --arg q "$QUERY" \
  '{"libraryName": $lib, "query": $q}')

RESULT=$("$MCP_CALL" "$CONTEXT7_URL" "resolve-library-id" "$ARGS")

if [[ -z "$RESULT" ]]; then
  echo "No results found for: $LIBRARY_NAME" >&2
  exit 1
fi

echo ""
echo "📚 Matching libraries for \"$LIBRARY_NAME\":"
echo "──────────────────────────────────────────────"
echo "$RESULT"
echo ""
echo "💡 Copy the 'Context7-compatible library ID' and use it with:"
echo "   context7-docs.sh <library-id> [topic]"
