#!/usr/bin/env bash
# x-search.sh — Search recent tweets via X API v2
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") QUERY [OPTIONS]

Search recent tweets (last 7 days) via X API v2.

Arguments:
  QUERY                   Search query (supports X query operators)

Options:
  --max NUM               Max results 10-100 (default: 10)
  --json                  Output raw JSON
  -h, --help              Show this help

Query Operators:
  from:user, to:user, #hashtag, "exact phrase", lang:en, -is:retweet, has:links

Environment:
  X_BEARER_TOKEN          Required. Your X API bearer token.

Examples:
  $(basename "$0") "OpenAI"
  $(basename "$0") "from:elonmusk -is:retweet" --max 20
EOF
  exit "${1:-0}"
}

if [[ -z "${X_BEARER_TOKEN:-}" ]]; then
  echo "Error: X_BEARER_TOKEN environment variable is not set." >&2
  exit 1
fi

MAX=10
JSON_OUTPUT=false
QUERY=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --max) MAX="$2"; shift 2 ;;
    --json) JSON_OUTPUT=true; shift ;;
    *)
      if [[ -z "$QUERY" ]]; then QUERY="$1"; shift
      else echo "Error: Unexpected argument: $1" >&2; usage 1; fi
      ;;
  esac
done

if [[ -z "$QUERY" ]]; then
  echo "Error: No query provided." >&2; usage 1
fi

ENCODED_QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('$QUERY'))" 2>/dev/null || echo "$QUERY")

RESPONSE=$(curl -s -w "\n%{http_code}" \
  "https://api.x.com/2/tweets/search/recent?query=${ENCODED_QUERY}&max_results=${MAX}&tweet.fields=created_at,public_metrics,text,author_id&expansions=author_id&user.fields=username,name" \
  -H "Authorization: Bearer $X_BEARER_TOKEN")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [[ "$HTTP_CODE" -ne 200 ]]; then
  echo "Error: API returned HTTP $HTTP_CODE" >&2
  echo "$BODY" >&2
  exit 1
fi

if $JSON_OUTPUT; then
  echo "$BODY"
else
  echo "$BODY" | jq -r '
    (.includes.users // []) as $users |
    (.data // [])[] |
    ($users[] | select(.id == .author_id) | .username) as $uname |
    "[@\($uname // .author_id)] \(.text)\n  \(.created_at) | ❤️ \(.public_metrics.like_count) 🔁 \(.public_metrics.retweet_count)\n"
  ' 2>/dev/null || echo "$BODY" | jq '.'
fi
