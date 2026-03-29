#!/usr/bin/env bash
# sarvam-tts.sh — Text-to-Speech using Sarvam AI Bulbul v3
# Converts text to speech in 22+ Indian languages.
set -euo pipefail

usage() {
  cat <<EOF
Usage: $(basename "$0") TEXT [OPTIONS]

Convert text to speech using Sarvam AI Bulbul v3.

Arguments:
  TEXT                    Text to convert to speech

Options:
  --lang CODE             Language code (default: hi-IN)
  --speaker NAME          Speaker voice (default: aditya)
  --output FILE           Output file path (default: output.mp3)
  --format FORMAT         Audio format: mp3,wav,aac,opus,flac (default: mp3)
  --pace FLOAT            Speech pace 0.5-2.0 (default: 1.0)
  --sample-rate INT       Sample rate: 8000,16000,22050,44100 (default: 22050)
  --stream                Use streaming endpoint (better for long text)
  -h, --help              Show this help

Environment:
  SARVAM_API_KEY          Required. Your Sarvam AI API key.

Examples:
  $(basename "$0") "नमस्ते दुनिया" --lang hi-IN --speaker aditya
  $(basename "$0") "Hello world" --lang en-IN --speaker amelia --output hello.mp3
  $(basename "$0") "Long text..." --stream --output long.mp3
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
LANG_CODE="hi-IN"
SPEAKER="aditya"
OUTPUT="output.mp3"
FORMAT="mp3"
PACE="1.0"
SAMPLE_RATE="22050"
STREAM=false
TEXT=""

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --lang) LANG_CODE="$2"; shift 2 ;;
    --speaker) SPEAKER="$2"; shift 2 ;;
    --output) OUTPUT="$2"; shift 2 ;;
    --format) FORMAT="$2"; shift 2 ;;
    --pace) PACE="$2"; shift 2 ;;
    --sample-rate) SAMPLE_RATE="$2"; shift 2 ;;
    --stream) STREAM=true; shift ;;
    *)
      if [[ -z "$TEXT" ]]; then
        TEXT="$1"; shift
      else
        echo "Error: Unexpected argument: $1" >&2; usage 1
      fi
      ;;
  esac
done

if [[ -z "$TEXT" ]]; then
  echo "Error: No text provided." >&2
  usage 1
fi

if $STREAM; then
  # Streaming endpoint — returns raw audio bytes
  echo "Generating speech (streaming)..." >&2
  HTTP_CODE=$(curl -s -w "%{http_code}" -o "$OUTPUT" \
    -X POST "https://api.sarvam.ai/text-to-speech/stream" \
    -H "api-subscription-key: $SARVAM_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$(jq -n \
      --arg text "$TEXT" \
      --arg lang "$LANG_CODE" \
      --arg speaker "$SPEAKER" \
      --arg format "$FORMAT" \
      --argjson pace "$PACE" \
      --argjson sr "$SAMPLE_RATE" \
      '{text: $text, target_language_code: $lang, speaker: $speaker, model: "bulbul:v3", pace: $pace, speech_sample_rate: $sr, output_audio_codec: $format, enable_preprocessing: true}'
    )")

  if [[ "$HTTP_CODE" -ne 200 ]]; then
    echo "Error: API returned HTTP $HTTP_CODE" >&2
    cat "$OUTPUT" >&2
    exit 1
  fi
else
  # Batch endpoint — returns base64 audio in JSON
  echo "Generating speech (batch)..." >&2
  RESPONSE=$(curl -s -w "\n%{http_code}" \
    -X POST "https://api.sarvam.ai/text-to-speech" \
    -H "API-Subscription-Key: $SARVAM_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$(jq -n \
      --arg text "$TEXT" \
      --arg lang "$LANG_CODE" \
      --arg speaker "$SPEAKER" \
      '{inputs: [$text], target_language_code: $lang, speaker: $speaker, model: "bulbul:v3"}'
    )")

  HTTP_CODE=$(echo "$RESPONSE" | tail -1)
  BODY=$(echo "$RESPONSE" | sed '$d')

  if [[ "$HTTP_CODE" -ne 200 ]]; then
    echo "Error: API returned HTTP $HTTP_CODE" >&2
    echo "$BODY" >&2
    exit 1
  fi

  # Extract base64 audio and decode
  echo "$BODY" | jq -r '.audios[0]' | base64 -d > "$OUTPUT"
fi

echo "Audio saved to: $OUTPUT" >&2
echo "$OUTPUT"
