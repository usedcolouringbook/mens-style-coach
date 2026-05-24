#!/usr/bin/env bash
# Script:      check-client-record.sh
# Layer:       60% (deterministic file existence check)
# Description: Check whether a client record exists for this session.
#              Checks both client-id.txt (runtime) and preferences.yaml (persistent).
# Output:      "exists:{uuid}" or "not_found"  (stdout)
# Exit codes:  0 = client record exists, 1 = no client record, 2 = usage error
# Idempotent:  Yes — read-only file check
#
# Usage:
#   ./check-client-record.sh [PROJECT_DIR]
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") [PROJECT_DIR]

Check whether a client record exists.

Arguments:
  PROJECT_DIR  Path to the project directory (default: current directory)

Output:
  "exists:{uuid}"    — client record found, UUID printed on same line
  "not_found"        — no record, skip routing

Exit codes:
  0  Record exists
  1  No record found
  2  Usage error

Examples:
  ./check-client-record.sh
  ./check-client-record.sh /path/to/project
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

PROJECT_DIR="${1:-$(pwd)}"

# Check for client-id.txt first (runtime marker)
CLIENT_ID_FILE="$PROJECT_DIR/client-id.txt"
if [[ -f "$CLIENT_ID_FILE" ]]; then
  CLIENT_UUID=$(cat "$CLIENT_ID_FILE")
  # Verify preferences.yaml exists for this client
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
  CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
  PREFERENCES_FILE="$CLIENTS_DIR/$CLIENT_UUID/preferences.yaml"
  
  if [[ -f "$PREFERENCES_FILE" ]]; then
    echo "exists:$CLIENT_UUID"
    exit 0
  fi
fi

echo "not_found"
exit 1
