#!/usr/bin/env bash
# sarvam-stt.sh — Speech-to-Text using Sarvam AI Saaras v3
# Transcribes audio in 22+ Indian languages.
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") AUDIO_FILE [OPTIONS]

Transcribe audio using Sarvam AI speech-to-text.

Arguments:
  AUDIO_FILE              Path to audio file (wav, mp3, etc.)

Options:
  --lang CODE             Language code (default: unknown = auto-detect)
  --model MODEL           STT model: saaras:v3, saarika:v2.5, saarika:flash (default: saaras:v3)
  --json                  Output raw JSON response
  -h, --help              Show this help

Environment:
  SARVAM_API_KEY          Required. Your Sarvam AI API key.

Examples:
  $(basename "$0") audio.wav
  $(basename "$0") audio.wav --lang hi-IN
  $(basename "$0") audio.mp3 --model saarika:flash --json
EOF
  exit "${1:-0}"
}

# Validate API key
if [[ -z "${SARVAM_API_KEY:-}" ]]; then
  echo "Error: SARVAM_API_KEY environment variable is not set." >&2
  echo "Set it with: export SARVAM_API_KEY=your_key_here" >&2
  exit 1
fi

# Defaults
LANG_CODE="unknown"
MODEL="saaras:v3"
JSON_OUTPUT=false
AUDIO_FILE=""

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --lang) LANG_CODE="$2"; shift 2 ;;
    --model) MODEL="$2"; shift 2 ;;
    --json) JSON_OUTPUT=true; shift ;;
    *)
      if [[ -z "$AUDIO_FILE" ]]; then
        AUDIO_FILE="$1"; shift
      else
        echo "Error: Unexpected argument: $1" >&2; usage 1
      fi
      ;;
  esac
done

if [[ -z "$AUDIO_FILE" ]]; then
  echo "Error: No audio file provided." >&2
  usage 1
fi

if [[ ! -f "$AUDIO_FILE" ]]; then
  echo "Error: File not found: $AUDIO_FILE" >&2
  exit 1
fi

echo "Transcribing: $AUDIO_FILE (lang=$LANG_CODE, model=$MODEL)..." >&2

RESPONSE=$(curl -s -w "\n%{http_code}" \
  -X POST "https://api.sarvam.ai/speech-to-text" \
  -H "API-Subscription-Key: $SARVAM_API_KEY" \
  -F "file=@$AUDIO_FILE" \
  -F "model=$MODEL" \
  -F "language_code=$LANG_CODE")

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
  TRANSCRIPT=$(echo "$BODY" | jq -r '.transcript // empty')
  if [[ -z "$TRANSCRIPT" ]]; then
    echo "Error: No transcript in response" >&2
    echo "$BODY" >&2
    exit 1
  fi
  echo "$TRANSCRIPT"
fi
