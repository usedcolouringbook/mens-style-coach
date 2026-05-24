#!/usr/bin/env bash
# Script:      create-session.sh
# Layer:       60% (deterministic file operations)
# Description: Create a new session YAML from template for an existing client.
#              Fills session_id, client_id, created_at in copy.
# Output:      two lines — session UUID (line 1), session file path (line 2)
# Exit codes:  0 = success, 1 = failure, 2 = usage error
# Idempotent:  NO — each call creates new session file.
#
# Usage:
#   ./create-session.sh CLIENT_UUID
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
TEMPLATES_DIR="$PROJECT_ROOT/templates"

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") CLIENT_UUID

Create a new session YAML from template for an existing client.

Arguments:
  CLIENT_UUID    The UUID of the client (from create-client.sh output)

Output:
  Line 1: session UUID
  Line 2: path to session file

Exit codes:
  0  Success — session file created
  1  Failure — client not found or other error
  2  Usage error

Examples:
  ./create-session.sh a1b2c3d4-e5f6-7890-abcd-ef1234567890
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

CLIENT_UUID="${1:-}"
if [[ -z "$CLIENT_UUID" ]]; then
  echo "Error: CLIENT_UUID is required" >&2
  usage
fi

CLIENT_DIR="$CLIENTS_DIR/$CLIENT_UUID"
SESSION_TEMPLATE="$TEMPLATES_DIR/session-template.yaml"

if [[ ! -d "$CLIENT_DIR" ]]; then
  echo "Error: client directory not found at $CLIENT_DIR" >&2
  exit 1
fi

if [[ ! -f "$SESSION_TEMPLATE" ]]; then
  echo "Error: session template not found at $SESSION_TEMPLATE" >&2
  exit 1
fi

# Generate session UUID
SESSION_UUID=$(uuidgen)
SESSION_FILE="$CLIENT_DIR/session-${SESSION_UUID}.yaml"
CREATED_AT=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Copy template and fill in header fields
cp "$SESSION_TEMPLATE" "$SESSION_FILE"

# Use sed to replace placeholders (in-place)
sed -i '' "s/session_id: ~$/session_id: \"$SESSION_UUID\"/" "$SESSION_FILE"
sed -i '' "s/client_id: ~$/client_id: \"$CLIENT_UUID\"/" "$SESSION_FILE"
sed -i '' "s/created_at: ~$/created_at: \"$CREATED_AT\"/" "$SESSION_FILE"

# Output session UUID and file path
echo "$SESSION_UUID"
echo "$SESSION_FILE"
exit 0
