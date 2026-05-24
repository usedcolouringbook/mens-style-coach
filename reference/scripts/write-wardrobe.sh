#!/usr/bin/env bash
# Script:      write-wardrobe.sh
# Layer:       60% (deterministic YAML append)
# Description: Append an open item to preferences.yaml.
#              Write operations only — structured fields, not free-form edits.
#              Session notes go to narrative-master.md via parse-narrative.sh.
# Output:      "updated: preferences.yaml"  (stdout on success)
# Exit codes:  0 = record updated
#              1 = record not found, parse error, or write failure
#              2 = usage error
# Idempotent:  NO — appends to lists; running twice appends twice.
#              Gate: requires --confirm flag to execute.
#              Blast radius: single file, single client project, reversible with git.
#
# Usage:
#   ./write-wardrobe.sh --type TYPE --content "TEXT" CLIENT_UUID [--confirm] [PROJECT_DIR]
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") --type open_item --content "TEXT" CLIENT_UUID [--confirm] [PROJECT_DIR]

Append an open item to preferences.yaml.
Session notes go to narrative-master.md via parse-narrative.sh — not this script.

Arguments:
  --type open_item  Only valid type (session notes use parse-narrative.sh)
  --content "TEXT"  The content to append (quoted string)
  CLIENT_UUID       The UUID of the client
  --confirm         Required flag — prevents accidental writes
  PROJECT_DIR       Path to the project directory (default: current directory)

Output:
  "updated: preferences.yaml"

Exit codes:
  0  Record updated
  1  Record not found, parse error, or write failure
  2  Usage error or missing --confirm

Gate:
  --confirm is required. Without it, the script prints what it would write
  and exits 0 (dry-run mode). This satisfies the Constraint 11 blast-radius
  gate for write operations.

Examples:
  # Dry run (shows what would be written):
  ./write-wardrobe.sh --type open_item --content "Navy trousers: hem to half break" uuid

  # Execute:
  ./write-wardrobe.sh --type open_item --content "Navy trousers: hem to half break" uuid --confirm
EOF
  exit 2
}

TYPE=""
CONTENT=""
CLIENT_UUID=""
CONFIRM=false
PROJECT_DIR=""

while [[ $# -gt 0 ]]; do
  case "${1:-}" in
    --help|-h) usage ;;
    --type)
      [[ -z "${2:-}" ]] && { echo "Error: --type requires a value" >&2; exit 2; }
      TYPE="$2"; shift 2 ;;
    --content)
      [[ -z "${2:-}" ]] && { echo "Error: --content requires a value" >&2; exit 2; }
      CONTENT="$2"; shift 2 ;;
    --confirm) CONFIRM=true; shift ;;
    *)
      # First positional arg is CLIENT_UUID, second is PROJECT_DIR
      if [[ -z "$CLIENT_UUID" ]]; then
        CLIENT_UUID="$1"
      elif [[ -z "$PROJECT_DIR" ]]; then
        PROJECT_DIR="$1"
      fi
      shift ;;
  esac
done

[[ -z "$TYPE" ]] && { echo "Error: --type is required" >&2; exit 2; }
[[ -z "$CONTENT" ]] && { echo "Error: --content is required" >&2; exit 2; }
[[ -z "$CLIENT_UUID" ]] && { echo "Error: CLIENT_UUID is required" >&2; exit 2; }

if [[ "$TYPE" != "open_item" ]]; then
  echo "Error: invalid type '${TYPE}'. Only 'open_item' is valid. Session notes use parse-narrative.sh." >&2
  exit 2
fi

PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
RECORD="$CLIENTS_DIR/$CLIENT_UUID/preferences.yaml"

if [[ ! -f "$RECORD" ]]; then
  echo "Error: preferences.yaml not found at ${RECORD}" >&2
  exit 1
fi

DATE=$(date +"%Y-%m-%d")

APPEND="  - item: \"${CONTENT}\"\n    priority: medium\n    raised: \"${DATE}\""
SECTION="open_items"

if [[ "$CONFIRM" == false ]]; then
  echo "DRY RUN — would append to ${SECTION} in preferences.yaml:"
  echo ""
  printf "%b\n" "$APPEND"
  echo ""
  echo "Re-run with --confirm to execute."
  exit 0
fi

python3 - "$RECORD" "$SECTION" "$DATE" "$CONTENT" <<'PYEOF'
import sys, re

record_path, section, date, content = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]

with open(record_path) as f:
    text = f.read()

new_entry = f"\n  - item: \"{content}\"\n    priority: medium\n    raised: \"{date}\"\n"

# Append at end of the target section (naive but safe for append-only use)
pattern = rf"({section}:.*?)(\n\w)"
replacement = rf"\1{new_entry}\2"
new_text = re.sub(pattern, replacement, text, count=1, flags=re.DOTALL)

if new_text == text:
    # Section not found — append at end of file
    new_text = text.rstrip('\n') + f"\n\n{section}:{new_entry}"

with open(record_path, 'w') as f:
    f.write(new_text)

print(f"updated: {record_path}")
PYEOF

exit 0
