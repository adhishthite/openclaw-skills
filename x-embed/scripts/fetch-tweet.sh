#!/usr/bin/env bash
# fetch-tweet.sh — Extract tweet content via FxEmbed (primary) or X API v2 (fallback)
# Usage: fetch-tweet.sh <twitter/x URL or tweet ID> [--json]
#
# NEVER uses browser sessions/cookies. Only server-side APIs.

set -euo pipefail

URL="${1:-}"
JSON_MODE="${2:-}"

if [[ -z "$URL" ]]; then
  echo "Usage: fetch-tweet.sh <URL or tweet_id> [--json]" >&2
  exit 1
fi

# Extract tweet ID from various URL formats
TWEET_ID=""
if [[ "$URL" =~ ^[0-9]+$ ]]; then
  TWEET_ID="$URL"
elif [[ "$URL" =~ /status/([0-9]+) ]]; then
  TWEET_ID="${BASH_REMATCH[1]}"
elif [[ "$URL" =~ /([0-9]+)$ ]]; then
  TWEET_ID="${BASH_REMATCH[1]}"
fi

if [[ -z "$TWEET_ID" ]]; then
  echo "ERROR: Could not extract tweet ID from: $URL" >&2
  exit 1
fi

# Extract username if present
USERNAME=""
if [[ "$URL" =~ (twitter\.com|x\.com|fxtwitter\.com|fixupx\.com)/([A-Za-z0-9_]+)/status/ ]]; then
  USERNAME="${BASH_REMATCH[2]}"
fi

# --- Method 1: FxEmbed (via API endpoint) ---
FX_URL="https://api.fxtwitter.com/status/${TWEET_ID}"
if [[ -n "$USERNAME" ]]; then
  FX_URL="https://api.fxtwitter.com/${USERNAME}/status/${TWEET_ID}"
fi

FX_RESULT=$(curl -sf --max-time 10 "$FX_URL" 2>/dev/null || echo "FXFAIL")

if [[ "$FX_RESULT" != "FXFAIL" ]] && echo "$FX_RESULT" | jq -e '.tweet' >/dev/null 2>&1; then
  SOURCE="fxembed"
  TWEET_TEXT=$(echo "$FX_RESULT" | jq -r '.tweet.text // empty')
  AUTHOR_NAME=$(echo "$FX_RESULT" | jq -r '.tweet.author.name // empty')
  AUTHOR_HANDLE=$(echo "$FX_RESULT" | jq -r '.tweet.author.screen_name // empty')
  CREATED_AT=$(echo "$FX_RESULT" | jq -r '.tweet.created_at // empty')
  LIKES=$(echo "$FX_RESULT" | jq -r '.tweet.likes // 0')
  RETWEETS=$(echo "$FX_RESULT" | jq -r '.tweet.retweets // 0')
  REPLIES=$(echo "$FX_RESULT" | jq -r '.tweet.replies // 0')
  MEDIA_URLS=$(echo "$FX_RESULT" | jq -r '[.tweet.media.all[]?.url // empty] | join("\n")' 2>/dev/null || echo "")
  QUOTE_TEXT=$(echo "$FX_RESULT" | jq -r '.tweet.quote.text // empty' 2>/dev/null || echo "")
  QUOTE_AUTHOR=$(echo "$FX_RESULT" | jq -r '.tweet.quote.author.screen_name // empty' 2>/dev/null || echo "")

  if [[ "$JSON_MODE" == "--json" ]]; then
    echo "$FX_RESULT" | jq '{source: "fxembed", tweet: .tweet}'
    exit 0
  fi

else
  # --- Method 2: X API v2 fallback ---
  if [[ -z "${X_BEARER_TOKEN:-}" ]]; then
    echo "ERROR: FxEmbed failed and X_BEARER_TOKEN not set for fallback." >&2
    exit 1
  fi

  API_RESULT=$(curl -sf --max-time 10 \
    "https://api.x.com/2/tweets/${TWEET_ID}?tweet.fields=created_at,public_metrics,text,author_id,entities,attachments&expansions=author_id,attachments.media_keys&user.fields=username,name&media.fields=url,preview_image_url,type" \
    -H "Authorization: Bearer $X_BEARER_TOKEN" 2>/dev/null || echo "APIFAIL")

  if [[ "$API_RESULT" == "APIFAIL" ]] || echo "$API_RESULT" | jq -e '.errors' >/dev/null 2>&1; then
    echo "ERROR: Both FxEmbed and X API failed for tweet $TWEET_ID" >&2
    echo "$API_RESULT" >&2
    exit 1
  fi

  SOURCE="x-api-v2"
  TWEET_TEXT=$(echo "$API_RESULT" | jq -r '.data.text // empty')
  AUTHOR_NAME=$(echo "$API_RESULT" | jq -r '.includes.users[0].name // empty')
  AUTHOR_HANDLE=$(echo "$API_RESULT" | jq -r '.includes.users[0].username // empty')
  CREATED_AT=$(echo "$API_RESULT" | jq -r '.data.created_at // empty')
  LIKES=$(echo "$API_RESULT" | jq -r '.data.public_metrics.like_count // 0')
  RETWEETS=$(echo "$API_RESULT" | jq -r '.data.public_metrics.retweet_count // 0')
  REPLIES=$(echo "$API_RESULT" | jq -r '.data.public_metrics.reply_count // 0')
  MEDIA_URLS=$(echo "$API_RESULT" | jq -r '[.includes.media[]?.url // empty] | join("\n")' 2>/dev/null || echo "")
  QUOTE_TEXT=""
  QUOTE_AUTHOR=""

  if [[ "$JSON_MODE" == "--json" ]]; then
    echo "$API_RESULT" | jq --arg src "x-api-v2" '{source: $src, data: .}'
    exit 0
  fi
fi

# --- Human-readable output ---
echo "📝 @${AUTHOR_HANDLE} (${AUTHOR_NAME})"
echo "🕐 ${CREATED_AT}"
echo "---"
echo "$TWEET_TEXT"
if [[ -n "$QUOTE_TEXT" ]]; then
  echo ""
  echo "💬 Quote from @${QUOTE_AUTHOR}:"
  echo "$QUOTE_TEXT"
fi
if [[ -n "$MEDIA_URLS" ]]; then
  echo ""
  echo "📎 Media:"
  echo "$MEDIA_URLS"
fi
echo "---"
echo "❤️ ${LIKES}  🔁 ${RETWEETS}  💬 ${REPLIES}  [via ${SOURCE}]"
