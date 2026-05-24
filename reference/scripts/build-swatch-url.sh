#!/usr/bin/env bash
# Script:      build-swatch-url.sh
# Layer:       60% (deterministic URL construction)
# Description: Generate a colour group URL for the 4-quadrant colour UI.
#              Each group occupies one quadrant. 2–3 colours = strip. 4 colours = diamond.
# Output:      Two lines — SESSION_ID (line 1), full URL (line 2)
# Exit codes:  0 = success, 1 = config error, 2 = usage error
# Idempotent:  NO — generates a new UUID session on each call (by design)

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") "Label:HEX,HEX,HEX" [up to 4 groups]

Each argument is one colour group — a label and hex codes separated by a colon.
Hex codes are comma-separated, no # prefix. 2–4 colours per group.

  2–3 colours → horizontal strip
  4 colours   → diamond (□/□□/□)

Output (stdout):
  Line 1: SESSION_ID  (store this — needed for retrieve-palette.sh)
  Line 2: Full URL    (send to client)

Examples:
  $(basename "$0") "Wedding Day:9A6B4B,001F5B,36454F"

  $(basename "$0") \\
    "Wedding Day:9A6B4B,001F5B,36454F" \\
    "Rehearsal Dinner:C19A6B,355E3B,D2B48C,1C1C1C" \\
    "Day-Of Casual:708090,C3B091" \\
    "Travel Look:474747,8B6914,B2BEB5,6B3A2A"
EOF
  exit 2
}

[[ $# -eq 0 || "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage
[[ $# -gt 4 ]] && { echo "Error: maximum 4 groups (one per quadrant)" >&2; exit 2; }

source "$(dirname "$0")/config.sh"

if [[ "$SITE_URL" == "REPLACE_WITH_SITE_URL" ]]; then
  echo "Error: SITE_URL not configured. Edit scripts/config.sh first." >&2
  exit 1
fi

urlencode_label() {
  python3 -c "import urllib.parse, sys; print(urllib.parse.quote_plus(sys.argv[1]))" "$1"
}

SESSION_ID=$(uuidgen | tr '[:upper:]' '[:lower:]')
GROUP_NUM=0
JSON_GROUPS=""

for spec in "$@"; do
  GROUP_NUM=$((GROUP_NUM + 1))

  LABEL="${spec%%:*}"
  HEXES_RAW="${spec#*:}"

  if [[ -z "$LABEL" || -z "$HEXES_RAW" || "$LABEL" == "$spec" ]]; then
    echo "Error: group ${GROUP_NUM} must be in format 'Label:HEX,HEX,...'" >&2
    exit 2
  fi

  IFS=',' read -ra HEX_ARRAY <<< "$HEXES_RAW"

  if [[ ${#HEX_ARRAY[@]} -lt 2 || ${#HEX_ARRAY[@]} -gt 4 ]]; then
    echo "Error: '${LABEL}' has ${#HEX_ARRAY[@]} colour(s) — must be 2–4" >&2
    exit 2
  fi

  JSON_HEXES=""
  for hex in "${HEX_ARRAY[@]}"; do
    HEX_CLEAN=$(echo "$hex" | tr '[:lower:]' '[:upper:]' | tr -d '# ')
    if [[ ! "$HEX_CLEAN" =~ ^[0-9A-F]{6}$ ]]; then
      echo "Error: '${hex}' in '${LABEL}' is not a valid 6-character hex code" >&2
      exit 2
    fi
    JSON_HEXES="${JSON_HEXES:+${JSON_HEXES},}\"${HEX_CLEAN}\""
  done

  ESCAPED_LABEL=$(echo "$LABEL" | sed 's/"/\\"/g')
  GROUP_JSON="{\"label\":\"${ESCAPED_LABEL}\",\"hexes\":[${JSON_HEXES}]}"
  JSON_GROUPS="${JSON_GROUPS:+${JSON_GROUPS},}${GROUP_JSON}"
done

PAYLOAD="{\"groups\":[${JSON_GROUPS}]}"

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
  -X POST \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD" \
  "${SITE_URL}/api/palette/${SESSION_ID}" 2>/dev/null || echo "000")

if [[ "$HTTP_STATUS" != "200" ]]; then
  echo "Error: failed to create palette session (HTTP ${HTTP_STATUS})" >&2
  exit 1
fi

echo "$SESSION_ID"
echo "${SITE_URL}/?s=${SESSION_ID}"
exit 0
