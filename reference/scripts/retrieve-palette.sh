#!/usr/bin/env bash
# Script:      retrieve-palette.sh
# Layer:       60% (deterministic fetch + YAML generation)
# Description: Retrieve the current palette from the Vercel palette API and
#              output a color_verification_packet matching reference/manifest.yaml.
# Output:      color_verification_packet YAML  (stdout)
# Exit codes:  0 = palette retrieved and output written
#              1 = session not found, network error, or parse failure
#              2 = usage error
# Idempotent:  Yes — GET operation; repeated calls return the same result
#              (until the 24h session TTL expires)

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") SESSION_ID

Retrieve a client-confirmed palette and output a color_verification_packet.

Arguments:
  SESSION_ID   Session ID returned by build-swatch-url.sh (line 1 of its output)

Output:
  color_verification_packet YAML (stdout), matching schema in reference/manifest.yaml

Exit codes:
  0  Palette retrieved successfully
  1  Session not found, network error, or JSON parse failure
  2  Usage error

Examples:
  ./retrieve-palette.sh abc123-uuid-here
  OUTPUT=$(./retrieve-palette.sh abc123-uuid-here)
EOF
  exit 2
}

[[ $# -eq 0 || "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

source "$(dirname "$0")/config.sh"

SESSION_ID="$1"
SCRIPT_DIR="$(dirname "$0")"

if [[ "$SITE_URL" == "REPLACE_WITH_SITE_URL" ]]; then
  echo "Error: SITE_URL not configured. Edit scripts/config.sh first." >&2
  exit 1
fi

HTTP_STATUS=$(curl -s -o /tmp/_palette_response.json -w "%{http_code}" \
  "${SITE_URL}/api/palette/${SESSION_ID}" 2>/dev/null || echo "000")

if [[ "$HTTP_STATUS" != "200" ]]; then
  echo "Error: palette not found for session '${SESSION_ID}' (HTTP ${HTTP_STATUS})" >&2
  rm -f /tmp/_palette_response.json
  exit 1
fi

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Parse JSON via stdin — avoids string interpolation fragility
COLORS=$(python3 - <<'PYEOF'
import sys, json
with open('/tmp/_palette_response.json') as f:
    data = json.load(f)
groups = data.get('groups', [])
for g in groups:
    label = g.get('label', '')
    for hex_val in g.get('hexes', []):
        print(f"{label}\t{hex_val}")
PYEOF
) || {
  echo "Error: failed to parse palette JSON" >&2
  rm -f /tmp/_palette_response.json
  exit 1
}

rm -f /tmp/_palette_response.json

echo "color_verification_packet:"
echo "  session_id: \"${SESSION_ID}\""
echo "  confirmed_palette:"

while IFS=$'\t' read -r label hex_val; do
  [[ -z "$hex_val" ]] && continue
  HEX_CLEAN=$(echo "$hex_val" | tr '[:lower:]' '[:upper:]' | tr -d '#')
  ANCHOR=$("${SCRIPT_DIR}/hex-to-anchor.sh" "$HEX_CLEAN" 2>/dev/null || echo "Unknown — #${HEX_CLEAN}")
  echo "    - group: \"${label}\""
  echo "      hex: \"#${HEX_CLEAN}\""
  echo "      anchor: \"${ANCHOR}\""
done <<< "$COLORS"

echo "  confidence: 1.0"
echo "  trail:"
echo "    - specialist: \"color-specialist\""
echo "      timestamp: \"${TIMESTAMP}\""
echo "      action: \"created\""
echo "      confidence_delta: 1.0"
echo "      notes: \"Palette confirmed by client via color-ui\""

exit 0
