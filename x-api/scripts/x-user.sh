#!/usr/bin/env bash
# x-user.sh — Lookup X/Twitter user info via API v2
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") USERNAME [OPTIONS]

Lookup X user profile information.

Arguments:
  USERNAME                X username (without @)

Options:
  --id                    Treat argument as user ID instead of username
  --tweets NUM            Also fetch recent tweets (max 10-100)
  --json                  Output raw JSON
  -h, --help              Show this help

Environment:
  X_BEARER_TOKEN          Required. Your X API bearer token.

Examples:
  $(basename "$0") elonmusk
  $(basename "$0") 44196397 --id
  $(basename "$0") openai --tweets 5
EOF
  exit "${1:-0}"
}

if [[ -z "${X_BEARER_TOKEN:-}" ]]; then
  echo "Error: X_BEARER_TOKEN environment variable is not set." >&2
  exit 1
fi

BY_ID=false
TWEETS=0
JSON_OUTPUT=false
USER=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --id) BY_ID=true; shift ;;
    --tweets) TWEETS="$2"; shift 2 ;;
    --json) JSON_OUTPUT=true; shift ;;
    *)
      if [[ -z "$USER" ]]; then USER="$1"; shift
      else echo "Error: Unexpected argument: $1" >&2; usage 1; fi
      ;;
  esac
done

if [[ -z "$USER" ]]; then
  echo "Error: No username provided." >&2; usage 1
fi

FIELDS="user.fields=public_metrics,description,created_at,verified,profile_image_url"

if $BY_ID; then
  URL="https://api.x.com/2/users/${USER}?${FIELDS}"
else
  URL="https://api.x.com/2/users/by/username/${USER}?${FIELDS}"
fi

RESPONSE=$(curl -s -w "\n%{http_code}" "$URL" -H "Authorization: Bearer $X_BEARER_TOKEN")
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
  echo "$BODY" | jq -r '.data | "👤 @\(.username) (\(.name))\n📝 \(.description // "No bio")\n📅 Joined: \(.created_at)\n📊 Followers: \(.public_metrics.followers_count) | Following: \(.public_metrics.following_count) | Tweets: \(.public_metrics.tweet_count)"'
fi

# Optionally fetch recent tweets
if [[ "$TWEETS" -gt 0 ]]; then
  USER_ID=$(echo "$BODY" | jq -r '.data.id')
  echo -e "\n--- Recent Tweets ---" >&2
  TRESP=$(curl -s "https://api.x.com/2/users/${USER_ID}/tweets?max_results=${TWEETS}&tweet.fields=created_at,public_metrics,text" \
    -H "Authorization: Bearer $X_BEARER_TOKEN")
  if $JSON_OUTPUT; then
    echo "$TRESP"
  else
    echo "$TRESP" | jq -r '(.data // [])[] | "\(.text)\n  \(.created_at) | ❤️ \(.public_metrics.like_count) 🔁 \(.public_metrics.retweet_count)\n"'
  fi
fi
