#!/usr/bin/env bash
# context7-docs.sh — Fetch documentation for a library from Context7
# Usage: context7-docs.sh <library-id> [query/topic]
# Example: context7-docs.sh "/vercel/next.js" "how to use app router"
#          context7-docs.sh "/websites/react_dev" "useEffect cleanup"
#
# Run context7-resolve.sh first to find the correct library ID.
# Both 'libraryId' and 'query' are required by the Context7 API.
# If query/topic is omitted, a generic "overview and usage" query is used.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MCP_CALL="$SCRIPT_DIR/mcp-call.sh"
CONTEXT7_URL="https://mcp.context7.com/mcp"

if [[ $# -lt 1 ]]; then
  echo "Usage: context7-docs.sh <library-id> [query/topic]" >&2
  echo "Example: context7-docs.sh \"/vercel/next.js\" \"app router setup\"" >&2
  echo ""
  echo "To find a library ID, run: context7-resolve.sh <library-name>" >&2
  exit 1
fi

LIBRARY_ID="$1"
QUERY="${2:-overview and usage examples}"

echo "📖 Fetching docs for: $LIBRARY_ID" >&2
echo "   Query: $QUERY" >&2

ARGS=$(jq -n \
  --arg id "$LIBRARY_ID" \
  --arg q "$QUERY" \
  '{"libraryId": $id, "query": $q}')

RESULT=$("$MCP_CALL" "$CONTEXT7_URL" "query-docs" "$ARGS")

if [[ -z "$RESULT" ]]; then
  echo "No documentation found for: $LIBRARY_ID" >&2
  exit 1
fi

echo ""
echo "════════════════════════════════════════════════"
echo "  Context7 Docs: $LIBRARY_ID"
echo "  Query: $QUERY"
echo "════════════════════════════════════════════════"
echo ""
echo "$RESULT"
