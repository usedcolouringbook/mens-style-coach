#!/usr/bin/env bash
# Script:      create-client.sh
# Layer:       60% (deterministic file operations)
# Description: Create a new persistent client folder with preferences.yaml and narrative-master.md.
#              Generates UUID, creates $CLIENTS_DIR/{uuid}/, copies templates.
# Output:      client UUID (stdout)
# Exit codes:  0 = success, 1 = failure, 2 = usage error
# Idempotent:  NO — generates new UUID. Gate: --confirm required.
#
# Usage:
#   ./create-client.sh --confirm
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
TEMPLATES_DIR="$PROJECT_ROOT/templates"

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") [--confirm]

Create a new persistent client folder with preferences.yaml and narrative-master.md.

Arguments:
  --confirm    Required flag — prevents accidental client creation

Output:
  UUID         Client UUID printed to stdout (for use with create-session.sh)

Exit codes:
  0  Success — client folder created
  1  Failure — missing --confirm or other error
  2  Usage error

Gate:
  --confirm is required to prevent accidental client creation.

Examples:
  ./create-client.sh
  ./create-client.sh --confirm
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

CONFIRM=false
[[ "${1:-}" == "--confirm" ]] && CONFIRM=true

if [[ "$CONFIRM" != "true" ]]; then
  echo "DRY RUN — would create new client folder. Re-run with --confirm to execute." >&2
  exit 1
fi

# Generate UUID
CLIENT_UUID=$(uuidgen)

# Create client directory
CLIENT_DIR="$CLIENTS_DIR/$CLIENT_UUID"
mkdir -p "$CLIENT_DIR"

# Copy preferences template
cp "$TEMPLATES_DIR/preferences-template.yaml" "$CLIENT_DIR/preferences.yaml"

# Create empty narrative-master.md
touch "$CLIENT_DIR/narrative-master.md"

# Write client ID to caller's cwd (script expects to be run from project root)
echo "$CLIENT_UUID" > "$(pwd)/client-id.txt"

# Output client UUID
echo "$CLIENT_UUID"
exit 0
