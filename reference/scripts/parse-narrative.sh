#!/usr/bin/env bash
# Script:      parse-narrative.sh
# Layer:       60% (deterministic YAML read + append)
# Description: Extract narrative block from session YAML and append to narrative-master.md.
#              Idempotent — marker prevents duplicate appends.
# Output:      "appended" or "already_present"
# Exit codes:  0 = success, 1 = failure, 2 = usage error
# Idempotent:  YES — marker prevents duplicate appends.
#
# Usage:
#   ./parse-narrative.sh SESSION_YAML
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") SESSION_YAML

Extract narrative block from session YAML and append to narrative-master.md.

Arguments:
  SESSION_YAML    Path to the session YAML file

Output:
  "appended"        — narrative extracted and appended
  "already_present" — marker found, skip append

Exit codes:
  0  Success
  1  Failure — missing file or parse error
  2  Usage error

Examples:
  ./parse-narrative.sh mens-style-coach-clients/uuid/session-uuid.yaml
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

SESSION_YAML="${1:-}"
if [[ -z "$SESSION_YAML" ]]; then
  echo "Error: SESSION_YAML is required" >&2
  usage
fi

if [[ ! -f "$SESSION_YAML" ]]; then
  echo "Error: session YAML not found at $SESSION_YAML" >&2
  exit 1
fi

# Extract client_id from session YAML to build narrative-master path
CLIENT_ID=$(grep "^client_id:" "$SESSION_YAML" | sed 's/client_id: "\(.*\)"/\1/' | tr -d '"')
if [[ -z "$CLIENT_ID" ]]; then
  echo "Error: could not extract client_id from session YAML" >&2
  exit 1
fi

# Determine project root (two dirs up from clients folder)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
NARRATIVE_MASTER="$CLIENTS_DIR/$CLIENT_ID/narrative-master.md"

NARRATIVE_OUTPUT=$(python3 - "$SESSION_YAML" <<'PYEOF'
import sys, re

session_yaml = sys.argv[1]

with open(session_yaml) as f:
    content = f.read()

# Extract session_id
session_id_match = re.search(r'session_id:\s*"([^"]+)"', content)
if not session_id_match:
    print("Error: could not extract session_id from YAML", file=sys.stderr)
    sys.exit(1)
session_id = session_id_match.group(1)

# Extract narrative block
narrative_match = re.search(r'narrative:\s*(.+?)(?:\n\w|\Z)', content, re.DOTALL)
if not narrative_match:
    print("Error: could not extract narrative block from YAML", file=sys.stderr)
    sys.exit(1)

narrative = narrative_match.group(1).strip()
if not narrative or narrative == '~':
    print("Error: narrative block is empty or unresolved", file=sys.stderr)
    sys.exit(1)

# Clean up the narrative text
narrative_lines = []
for line in narrative.split('\n'):
    stripped = line.strip()
    if not stripped or stripped.startswith('#'):
        continue
    narrative_lines.append(stripped)

narrative_text = '\n'.join(narrative_lines)
print(f"{session_id}|{narrative_text}")
PYEOF
)

SESSION_ID=$(echo "$NARRATIVE_OUTPUT" | cut -d'|' -f1)
NARRATIVE_TEXT=$(echo "$NARRATIVE_OUTPUT" | cut -d'|' -f2-)

# Check if session marker already exists in narrative-master.md
SESSION_MARKER="<!-- session:${SESSION_ID} -->"

if grep -q "$SESSION_MARKER" "$NARRATIVE_MASTER"; then
  echo "already_present"
  exit 0
fi

# Append to narrative-master.md with marker and date
DATE=$(date -u +"%Y-%m-%d")
{
  echo ""
  echo "---"
  echo "$SESSION_MARKER"
  echo "$DATE"
  echo ""
  echo "$NARRATIVE_TEXT"
} >> "$NARRATIVE_MASTER"

echo "appended"
exit 0
