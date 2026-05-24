#!/usr/bin/env bash
# Script:      check-narrative-length.sh
# Layer:       60% (deterministic file read)
# Description: Check if narrative-master.md has exceeded the review threshold.
# Output:      "ok" (exit 0) or "review_needed" (exit 1)
# Exit codes:  0 = under threshold, 1 = at or over threshold
# Idempotent:  YES — read-only operation.
#
# Usage:
#   ./check-narrative-length.sh CLIENT_UUID
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") CLIENT_UUID [THRESHOLD]

Check if narrative-master.md has exceeded the review threshold.

Arguments:
  CLIENT_UUID   The UUID of the client
  THRESHOLD     Line count threshold (default: 150)

Output:
  "ok"          — under threshold
  "review_needed" — at or over threshold (also printed to stdout)

Exit codes:
  0  Under threshold
  1  At or over threshold

Examples:
  ./check-narrative-length.sh uuid
  ./check-narrative-length.sh uuid 200
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

CLIENT_UUID="${1:-}"
THRESHOLD="${2:-150}"

if [[ -z "$CLIENT_UUID" ]]; then
  echo "Error: CLIENT_UUID is required" >&2
  usage
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
NARRATIVE_MASTER="$CLIENTS_DIR/$CLIENT_UUID/narrative-master.md"

if [[ ! -f "$NARRATIVE_MASTER" ]]; then
  echo "Error: narrative-master.md not found at $NARRATIVE_MASTER" >&2
  exit 1
fi

LINE_COUNT=$(wc -l < "$NARRATIVE_MASTER")

if [[ $LINE_COUNT -ge $THRESHOLD ]]; then
  echo "review_needed"
  exit 1
else
  echo "ok"
  exit 0
fi
