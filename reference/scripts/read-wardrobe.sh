#!/usr/bin/env bash
# Script:      read-wardrobe.sh
# Layer:       60% (deterministic YAML read + filter)
# Description: Read preferences.yaml and surface relevant inventory for the
#              current session context. No external dependencies — stdlib only.
# Output:      YAML block — client_id + filtered wardrobe items  (stdout)
# Exit codes:  0 = record read and output written
#              1 = record not found or parse error
#              2 = usage error
# Idempotent:  Yes — read-only operation
#
# Usage:
#   ./read-wardrobe.sh [--filter CATEGORY] CLIENT_UUID [PROJECT_DIR]
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") [--filter CATEGORY] CLIENT_UUID [PROJECT_DIR]

Read preferences.yaml and output relevant wardrobe inventory.

Arguments:
  --filter CATEGORY  Filter by wardrobe category: suits, shirts, trousers,
                     shoes, outerwear, accessories, all (default: all)
  CLIENT_UUID        The UUID of the client (required)
  PROJECT_DIR        Path to the project directory (default: current directory)

Output:
  YAML block: client_id + filtered wardrobe items + style_profile + open_items

Exit codes:
  0  Record read successfully
  1  Record not found or parse error
  2  Usage error

Examples:
  ./read-wardrobe.sh uuid
  ./read-wardrobe.sh --filter suits uuid
  ./read-wardrobe.sh --filter shoes uuid /path/to/project
EOF
  exit 2
}

FILTER="all"
CLIENT_UUID=""
PROJECT_DIR=""

while [[ $# -gt 0 ]]; do
  case "${1:-}" in
    --help|-h) usage ;;
    --filter)
      [[ -z "${2:-}" ]] && { echo "Error: --filter requires a value" >&2; exit 2; }
      FILTER="$2"; shift 2 ;;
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

if [[ -z "$CLIENT_UUID" ]]; then
  echo "Error: CLIENT_UUID is required" >&2
  usage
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

VALID_FILTERS="suits shirts trousers shoes outerwear accessories all"
if ! echo "$VALID_FILTERS" | grep -qw "$FILTER"; then
  echo "Error: invalid filter '${FILTER}'. Valid: ${VALID_FILTERS}" >&2
  exit 2
fi

python3 - "$RECORD" "$FILTER" <<'PYEOF'
import sys, re

record_path = sys.argv[1]
category_filter = sys.argv[2]

try:
    with open(record_path) as f:
        lines = f.readlines()
except Exception as e:
    print(f"Error: could not read {record_path}: {e}", file=sys.stderr)
    sys.exit(1)

# Minimal line-based YAML parser — no external deps (mirrors validate-client-record.py)
# Extracts sections by tracking indentation level.

def get_sections(lines):
    """Return dict of section_name -> list of raw lines (including subsections)."""
    sections = {}
    current = None
    for line in lines:
        stripped = line.rstrip()
        if not stripped or stripped.lstrip().startswith('#'):
            continue
        indent = len(stripped) - len(stripped.lstrip())
        if indent == 0 and not stripped.startswith('-'):
            key = stripped.split(':')[0].strip()
            current = key
            sections[current] = []
        elif current:
            sections[current].append(line)
    return sections

def extract_client_id(client_lines):
    client_id = ''
    for line in client_lines:
        m = re.match(r'\s*client_id:\s+"([^"]+)"', line)
        if m: client_id = m.group(1).strip()
    return client_id

def extract_first_session(client_lines):
    first_session = ''
    for line in client_lines:
        m = re.match(r'\s*first_session:\s+"([^"]+)"', line)
        if m: first_session = m.group(1).strip()
    return first_session

def extract_style_profile(sp_lines):
    result = {}
    for line in sp_lines:
        m = re.match(r'\s+(\w+):\s+"([^"]+)"', line)
        if m:
            result[m.group(1).strip()] = m.group(2).strip()
    return result

def extract_open_items(oi_lines):
    items = []
    current = {}
    for line in oi_lines:
        m = re.match(r'\s+-\s+item:\s+"([^"]+)"', line)
        if m:
            if current: items.append(current)
            current = {'item': m.group(1).strip()}
        m = re.match(r'\s+priority:\s+(\w+)', line)
        if m and current: current['priority'] = m.group(1).strip()
    if current: items.append(current)
    return items

def extract_wardrobe_category(cat_lines):
    items = []
    current = {}
    for line in cat_lines:
        stripped = line.rstrip()
        if not stripped or stripped.lstrip().startswith('#'):
            continue
        # New item starts with "    - " at indent 4
        if re.match(r'    - ', stripped):
            if current: items.append(current)
            current = {}
            # Inline key: value after "- "
            rest = re.sub(r'^\s+-\s+', '', stripped)
            m = re.match(r'(\w+):\s+"([^"]*)"', rest)
            if m: current[m.group(1)] = m.group(2).strip().strip('"')
        elif re.match(r'      \w+:', stripped):
            m = re.match(r'\s+(\w+):\s+"([^"]*)"', stripped)
            if m: current[m.group(1)] = m.group(2).strip().strip('"')
    if current: items.append(current)
    return items

sections = get_sections(lines)

client_id = extract_client_id(sections.get('client', []))
first_session = extract_first_session(sections.get('client', []))
style_profile = extract_style_profile(sections.get('style_profile', []))
open_items = extract_open_items(sections.get('open_items', []))

wardrobe_sections = sections.get('wardrobe', [])

# Split wardrobe into sub-categories
wardrobe_by_cat = {}
current_cat = None
cat_lines = []
for line in wardrobe_sections:
    m = re.match(r'  (\w+):', line)
    if m:
        if current_cat: wardrobe_by_cat[current_cat] = cat_lines
        current_cat = m.group(1)
        cat_lines = []
    elif current_cat:
        cat_lines.append(line)
if current_cat: wardrobe_by_cat[current_cat] = cat_lines

# Output
print(f'client_id: "{client_id}"')
print(f'first_session: "{first_session}"')
print('wardrobe:')

cats = [category_filter] if category_filter != 'all' else list(wardrobe_by_cat.keys())
for cat in cats:
    if cat not in wardrobe_by_cat:
        continue
    items = extract_wardrobe_category(wardrobe_by_cat[cat])
    if not items:
        continue
    print(f'  {cat}:')
    for item in items:
        first = True
        for k, v in item.items():
            prefix = '    - ' if first else '      '
            first = False
            print(f'{prefix}{k}: "{v}"')

print('style_profile:')
for k, v in style_profile.items():
    print(f'  {k}: "{v}"')

if open_items:
    print('open_items:')
    for oi in open_items:
        print(f'  - item: "{oi.get("item", "")}"')
        print(f'    priority: {oi.get("priority", "medium")}')
PYEOF

exit 0
