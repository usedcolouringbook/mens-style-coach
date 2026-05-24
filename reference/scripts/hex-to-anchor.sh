#!/usr/bin/env bash
# Script:      hex-to-anchor.sh
# Layer:       60% (deterministic lookup)
# Description: Resolve a hex code to its Wada named anchor and description.
# Output:      Single line — "Name — Description"  (stdout)
# Exit codes:  0 = match found, 1 = no match (unknown color), 2 = usage error
# Idempotent:  Yes — same hex always returns same result

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") HEX

Resolve a hex code to its Wada named anchor.

Arguments:
  HEX   Hex value without # prefix, case-insensitive (e.g. 9A6B4B)

Output:
  Single line: "Name — Description"
  If no match: "Unknown — #HEX"

Exit codes:
  0  Match found
  1  No match in Wada table (output still written to stdout)
  2  Usage error

Examples:
  ./hex-to-anchor.sh 9A6B4B     → Cognac — Red-brown, warm leather
  ./hex-to-anchor.sh 001F5B     → Navy — Deep blue, near-black with blue cast
EOF
  exit 2
}

[[ $# -eq 0 || "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

source "$(dirname "$0")/config.sh"

TARGET=$(echo "$1" | tr '[:lower:]' '[:upper:]' | sed 's/#//')

if [[ ! "$TARGET" =~ ^[0-9A-F]{6}$ ]]; then
  echo "Error: '$1' is not a valid 6-character hex code" >&2
  exit 2
fi

MATCH=$(grep -i "\`#${TARGET}\`" "$WADA_COLORS_FILE" 2>/dev/null | head -1 || true)

if [[ -z "$MATCH" ]]; then
  echo "Unknown — #${TARGET}"
  exit 1
fi

NAME=$(echo "$MATCH" | awk -F'|' '{gsub(/^ +| +$/, "", $2); print $2}')
DESC=$(echo "$MATCH" | awk -F'|' '{gsub(/^ +| +$/, "", $4); print $4}')

echo "${NAME} — ${DESC}"
exit 0
