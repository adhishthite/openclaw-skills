#!/usr/bin/env bash
# x-post.sh — Post a tweet via X API v2 (with confirmation!)
# ⚠️ WRITE OPERATION — Always confirms before posting.
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") TEXT [OPTIONS]

Post a tweet via X API v2. Will ask for confirmation before posting.

Arguments:
  TEXT                    Tweet text (max 280 characters)

Options:
  --reply-to ID           Post as reply to tweet ID
  --yes                   Skip confirmation (use with caution!)
  --json                  Output raw JSON response
  -h, --help              Show this help

Environment (all required for posting):
  X_API_KEY               OAuth consumer key
  X_API_SECRET            OAuth consumer secret
  X_ACCESS_TOKEN          OAuth access token
  X_ACCESS_SECRET         OAuth access token secret

Examples:
  $(basename "$0") "Hello from OpenClaw!"
  $(basename "$0") "Great thread!" --reply-to 1234567890
EOF
  exit "${1:-0}"
}

# Validate OAuth credentials
MISSING=()
[[ -z "${X_API_KEY:-}" ]] && MISSING+=("X_API_KEY")
[[ -z "${X_API_SECRET:-}" ]] && MISSING+=("X_API_SECRET")
[[ -z "${X_ACCESS_TOKEN:-}" ]] && MISSING+=("X_ACCESS_TOKEN")
[[ -z "${X_ACCESS_SECRET:-}" ]] && MISSING+=("X_ACCESS_SECRET")

if [[ ${#MISSING[@]} -gt 0 ]]; then
  echo "Error: Missing required environment variables: ${MISSING[*]}" >&2
  echo "All four OAuth credentials are needed for posting." >&2
  exit 1
fi

REPLY_TO=""
SKIP_CONFIRM=false
JSON_OUTPUT=false
TEXT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --reply-to) REPLY_TO="$2"; shift 2 ;;
    --yes) SKIP_CONFIRM=true; shift ;;
    --json) JSON_OUTPUT=true; shift ;;
    *)
      if [[ -z "$TEXT" ]]; then TEXT="$1"; shift
      else echo "Error: Unexpected argument: $1" >&2; usage 1; fi
      ;;
  esac
done

if [[ -z "$TEXT" ]]; then
  echo "Error: No tweet text provided." >&2; usage 1
fi

# Check length
CHAR_COUNT=${#TEXT}
if [[ $CHAR_COUNT -gt 280 ]]; then
  echo "Error: Tweet is $CHAR_COUNT characters (max 280)." >&2
  exit 1
fi

# Build JSON payload
if [[ -n "$REPLY_TO" ]]; then
  PAYLOAD=$(jq -n --arg text "$TEXT" --arg reply "$REPLY_TO" \
    '{text: $text, reply: {in_reply_to_tweet_id: $reply}}')
else
  PAYLOAD=$(jq -n --arg text "$TEXT" '{text: $text}')
fi

# Confirmation
if ! $SKIP_CONFIRM; then
  echo "📝 Tweet to post ($CHAR_COUNT/280 chars):"
  echo "---"
  echo "$TEXT"
  echo "---"
  if [[ -n "$REPLY_TO" ]]; then
    echo "↩️  Replying to tweet: $REPLY_TO"
  fi
  read -rp "Post this tweet? [y/N] " CONFIRM
  if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Cancelled." >&2
    exit 0
  fi
fi

# Generate OAuth 1.0a signature and post
# Using Python for OAuth signing since curl doesn't natively support OAuth 1.0a
RESPONSE=$(python3 -c "
import json, sys, urllib.request, os
from urllib.request import Request

# OAuth 1.0a signature generation
import hmac, hashlib, base64, time, uuid
from urllib.parse import quote

method = 'POST'
url = 'https://api.x.com/2/tweets'
consumer_key = os.environ['X_API_KEY']
consumer_secret = os.environ['X_API_SECRET']
token = os.environ['X_ACCESS_TOKEN']
token_secret = os.environ['X_ACCESS_SECRET']

oauth_params = {
    'oauth_consumer_key': consumer_key,
    'oauth_nonce': uuid.uuid4().hex,
    'oauth_signature_method': 'HMAC-SHA1',
    'oauth_timestamp': str(int(time.time())),
    'oauth_token': token,
    'oauth_version': '1.0'
}

param_string = '&'.join(f'{quote(k, safe=\"\")}={quote(v, safe=\"\")}' for k, v in sorted(oauth_params.items()))
base_string = f'{method}&{quote(url, safe=\"\")}&{quote(param_string, safe=\"\")}'
signing_key = f'{quote(consumer_secret, safe=\"\")}&{quote(token_secret, safe=\"\")}'
signature = base64.b64encode(hmac.new(signing_key.encode(), base_string.encode(), hashlib.sha1).digest()).decode()
oauth_params['oauth_signature'] = signature

auth_header = 'OAuth ' + ', '.join(f'{quote(k, safe=\"\")}=\"{quote(v, safe=\"\")}\"' for k, v in sorted(oauth_params.items()))

payload = '''$PAYLOAD'''
req = Request(url, data=payload.encode(), headers={
    'Authorization': auth_header,
    'Content-Type': 'application/json'
})
try:
    resp = urllib.request.urlopen(req)
    print(resp.read().decode())
except urllib.error.HTTPError as e:
    print(json.dumps({'error': e.read().decode(), 'status': e.code}), file=sys.stderr)
    sys.exit(1)
")

if $JSON_OUTPUT; then
  echo "$RESPONSE"
else
  TWEET_ID=$(echo "$RESPONSE" | jq -r '.data.id // empty')
  if [[ -n "$TWEET_ID" ]]; then
    echo "✅ Tweet posted! ID: $TWEET_ID"
    echo "🔗 https://x.com/i/status/$TWEET_ID"
  else
    echo "Response: $RESPONSE"
  fi
fi
