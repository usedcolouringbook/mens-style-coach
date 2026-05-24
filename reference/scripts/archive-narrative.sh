#!/usr/bin/env bash
# Script:      archive-narrative.sh
# Layer:       60% (deterministic file rename + create)
# Description: Rename narrative-master.md to narrative-preference-summary-{n}.md
#              and create fresh empty narrative-master.md.
# Output:      archive filename (stdout)
# Exit codes:  0 = success, 1 = failure, 2 = usage error
# Idempotent:  NO — renames file. Gate: --confirm required.
#
# Usage:
#   ./archive-narrative.sh CLIENT_UUID [--confirm]
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") CLIENT_UUID [--confirm]

Archive narrative-master.md by renaming to narrative-preference-summary-{n}.md
and create fresh empty narrative-master.md.

Arguments:
  CLIENT_UUID   The UUID of the client
  --confirm     Required flag — prevents accidental archive

Output:
  archive_filename   Name of the archived file

Exit codes:
  0  Success — narrative archived
  1  Failure — missing --confirm or other error
  2  Usage error

Gate:
  --confirm is required to prevent accidental archive.

Examples:
  ./archive-narrative.sh uuid
  ./archive-narrative.sh uuid --confirm
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

CLIENT_UUID="${1:-}"
CONFIRM=false
[[ "${2:-}" == "--confirm" ]] && CONFIRM=true

if [[ -z "$CLIENT_UUID" ]]; then
  echo "Error: CLIENT_UUID is required" >&2
  usage
fi

if [[ "$CONFIRM" != "true" ]]; then
  echo "DRY RUN — would archive narrative. Re-run with --confirm to execute." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
NARRATIVE_MASTER="$CLIENTS_DIR/$CLIENT_UUID/narrative-master.md"

if [[ ! -f "$NARRATIVE_MASTER" ]]; then
  echo "Error: narrative-master.md not found at $NARRATIVE_MASTER" >&2
  exit 1
fi

# Find highest existing summary file number
MAX_N=0
for f in "$CLIENTS_DIR/$CLIENT_UUID"/narrative-preference-summary-*.md; do
  if [[ -f "$f" ]]; then
    n=$(basename "$f" | sed 's/narrative-preference-summary-\([0-9]*\)\.md/\1/')
    if [[ "$n" -gt "$MAX_N" ]]; then
      MAX_N=$n
    fi
  fi
done

NEW_N=$((MAX_N + 1))
ARCHIVE_NAME="narrative-preference-summary-${NEW_N}.md"
ARCHIVE_PATH="$CLIENTS_DIR/$CLIENT_UUID/$ARCHIVE_NAME"

# Rename master to archive
mv "$NARRATIVE_MASTER" "$ARCHIVE_PATH"

# Create fresh empty master
touch "$NARRATIVE_MASTER"

echo "$ARCHIVE_NAME"
exit 0
