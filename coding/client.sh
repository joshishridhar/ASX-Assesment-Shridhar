#!/usr/bin/env bash
set -euo pipefail

# --- Defaults ---
INPUT_FILE="${INPUT_FILE:-example.json}"
BASE_URL="${BASE_URL:-https://example.com}"

# --- Functions ---
usage() {
  cat <<EOF
Usage: $0 [-f input_file] [-u base_url]

Options:
  -f FILE   Input JSON file (default: $INPUT_FILE)
  -u URL    Base service URL (default: $BASE_URL)
  -h        Show this help message
EOF
  exit 1
}

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >&2
}

fail() {
  log "ERROR: $*"
  exit 1
}

# --- Parse CLI args ---
while getopts ":f:u:h" opt; do
  case $opt in
    f) INPUT_FILE="$OPTARG" ;;
    u) BASE_URL="$OPTARG" ;;
    h) usage ;;
    \?) fail "Invalid option: -$OPTARG" ;;
    :) fail "Option -$OPTARG requires an argument." ;;
  esac
done

ENDPOINT="$BASE_URL/service/generate"

# --- Validate file ---
if [[ ! -f "$INPUT_FILE" ]]; then
  fail "Input file $INPUT_FILE not found"
fi

log "Validating JSON in $INPUT_FILE"
if ! jq empty "$INPUT_FILE" >/dev/null 2>&1; then
  fail "Invalid JSON in $INPUT_FILE"
fi

# --- Filter JSON ---
log "Filtering objects with private=false"
FILTERED_JSON=$(jq '[.[] | select(.private == false)]' "$INPUT_FILE")

if [[ $(echo "$FILTERED_JSON" | jq 'length') -eq 0 ]]; then
  log "No public objects to send. Exiting."
  exit 0
fi

# --- POST request ---
log "Sending POST request to $ENDPOINT"
HTTP_RESPONSE=$(mktemp)
HTTP_CODE=$(curl -s -w "%{http_code}" -o "$HTTP_RESPONSE" \
  -H "Content-Type: application/json" \
  -X POST "$ENDPOINT" \
  -d "$FILTERED_JSON") || fail "Curl request failed"

if [[ "$HTTP_CODE" -ne 200 ]]; then
  cat "$HTTP_RESPONSE" >&2
  rm -f "$HTTP_RESPONSE"
  fail "Server returned HTTP $HTTP_CODE"
fi

# --- Parse response ---
log "Processing server response"
if ! jq empty "$HTTP_RESPONSE" >/dev/null 2>&1; then
  rm -f "$HTTP_RESPONSE"
  fail "Server response was not valid JSON"
fi

jq -r 'to_entries[] | select(.value.valid == true) | .key' "$HTTP_RESPONSE"

rm -f "$HTTP_RESPONSE"