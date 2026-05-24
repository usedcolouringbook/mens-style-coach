#!/usr/bin/env bash
# Script:      update-preferences.sh
# Layer:       60% (deterministic YAML merge)
# Description: Merge session data into preferences.yaml for an existing client.
#              Wardrobe dedup by type+colour, recommendations → open_items,
#              confirmed palette appended, session index append-only.
# Output:      "updated: preferences.yaml" or "no_change: already present"
# Exit codes:  0 = success, 1 = failure, 2 = usage error
# Idempotent:  YES — session UUID in index prevents duplicate entries.
#
# Usage:
#   ./update-preferences.sh SESSION_YAML CLIENT_UUID
#

set -euo pipefail

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") SESSION_YAML CLIENT_UUID

Merge session data into preferences.yaml for an existing client.

Arguments:
  SESSION_YAML    Path to the session YAML file
  CLIENT_UUID     The UUID of the client

Output:
  "updated: preferences.yaml"     — merged successfully
  "no_change: already present"    — session UUID already in index, skipped

Exit codes:
  0  Success
  1  Failure — missing file or merge error
  2  Usage error

Examples:
  ./update-preferences.sh mens-style-coach-clients/uuid/session-uuid.yaml uuid
EOF
  exit 2
}

[[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && usage

SESSION_YAML="${1:-}"
CLIENT_UUID="${2:-}"

if [[ -z "$SESSION_YAML" || -z "$CLIENT_UUID" ]]; then
  echo "Error: SESSION_YAML and CLIENT_UUID are required" >&2
  usage
fi

if [[ ! -f "$SESSION_YAML" ]]; then
  echo "Error: session YAML not found at $SESSION_YAML" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CLIENTS_DIR="$(dirname "$(dirname "$PROJECT_ROOT")")/mens-style-coach-clients"
PREFERENCES_FILE="$CLIENTS_DIR/$CLIENT_UUID/preferences.yaml"

if [[ ! -f "$PREFERENCES_FILE" ]]; then
  echo "Error: preferences.yaml not found at $PREFERENCES_FILE" >&2
  exit 1
fi

python3 - "$SESSION_YAML" "$PREFERENCES_FILE" <<'PYEOF'
import sys, re
from datetime import datetime, timezone

session_path   = sys.argv[1]
prefs_path     = sys.argv[2]

with open(session_path) as f:
    sess = f.read()

with open(prefs_path) as f:
    prefs = f.read()

# ── helpers ────────────────────────────────────────────────────────────────

def get_scalar(text, key):
    """Extract a top-level or indented scalar: key: "value" or key: value"""
    m = re.search(rf'(?m)^\s*{re.escape(key)}:\s*"?([^"\n~]+)"?\s*$', text)
    return m.group(1).strip() if m else ''

def get_list_of_dicts(text, section):
    """
    Extract a YAML list-of-dicts under `section:` (indented block).
    Stops at the next top-level or same-level key.
    Returns list of {key: value} dicts.
    """
    # Find the section line
    m = re.search(rf'(?m)^(\s*){re.escape(section)}:\s*\n(.*?)(?=\n\1\S|\Z)', text, re.DOTALL)
    if not m:
        return []
    block = m.group(2)
    indent = len(m.group(1)) + 2  # items are 2 more spaces than section key

    items = []
    current = {}
    item_indent = indent  # the `- ` indent level

    for line in block.split('\n'):
        stripped = line.rstrip()
        if not stripped or stripped.lstrip().startswith('#'):
            continue

        # New list item: `- ` sits exactly at item_indent spaces
        item_match = re.match(r'^(\s+)-\s+(\w[^:]*?):\s*(.*)', stripped)
        if item_match and len(item_match.group(1)) == item_indent:
            if current:
                items.append(current)
            current = {item_match.group(2).strip(): item_match.group(3).strip().strip('"')}
            continue

        # Continuation key inside current item (deeper indent)
        cont_match = re.match(r'^(\s+)(\w[^:]+?):\s*(.*)', stripped)
        if cont_match and len(cont_match.group(1)) > item_indent and current:
            current[cont_match.group(2).strip()] = cont_match.group(3).strip().strip('"')

    if current:
        items.append(current)
    return [i for i in items if i]

def get_list_of_strings(text, section):
    """
    Extract a YAML list of plain strings under section:.
    Handles both block style and flow style: section: ["a", "b"].
    """
    # Flow style on same line: section: ["a", "b"]
    flow = re.search(rf'(?m)^\s*{re.escape(section)}:\s*\[([^\]]*)\]', text)
    if flow:
        # Extract quoted strings respecting commas inside quotes
        return re.findall(r'"([^"]+)"', flow.group(1))

    # Block style
    m = re.search(rf'(?m)^(\s*){re.escape(section)}:\s*\n(.*?)(?=\n\1\S|\Z)', text, re.DOTALL)
    if not m:
        return []
    block = m.group(2)
    items = []
    for line in block.split('\n'):
        stripped = line.strip()
        if not stripped or stripped.startswith('#'):
            continue
        val_match = re.match(r'-\s+"?([^"]+)"?\s*$', stripped)
        if val_match:
            items.append(val_match.group(1).strip())
    return items

def insert_under_key(text, key_pattern, new_block):
    """
    Insert `new_block` just before the next top-level key after key_pattern,
    or at end-of-file if key_pattern is the last section.
    key_pattern: regex matching the section header line (e.g. r'^sessions:')
    """
    # Find the key line
    m = re.search(key_pattern, text, re.MULTILINE)
    if not m:
        return text + '\n' + new_block
    key_end = m.end()
    # Find next top-level key (line starting at col 0 with word char, not a comment)
    rest = text[key_end:]
    next_key = re.search(r'\n(?=[a-zA-Z])', rest)
    if next_key:
        insert_pos = key_end + next_key.start() + 1  # after the \n
        return text[:insert_pos] + new_block + text[insert_pos:]
    else:
        # key_pattern is last section — append at end
        return text.rstrip('\n') + '\n' + new_block + '\n'

def insert_under_nested_key(text, parent, child, new_block):
    """
    Insert `new_block` under parent.child (2-level nesting).
    parent: top-level key (e.g. 'wardrobe')
    child:  second-level key (e.g. 'suits')
    """
    # Regex: find '  child:\n' inside parent block
    # Find parent block boundaries
    parent_m = re.search(rf'(?m)^{re.escape(parent)}:\n', text)
    if not parent_m:
        return text
    parent_start = parent_m.end()

    # Find next top-level key after parent
    next_top = re.search(r'(?m)^\S', text[parent_start:])
    parent_end = parent_start + (next_top.start() if next_top else len(text[parent_start:]))
    parent_block = text[parent_start:parent_end]

    # Find child inside parent block
    child_m = re.search(rf'(?m)^  {re.escape(child)}:\s*\n', parent_block)
    if not child_m:
        return text
    child_end_in_block = child_m.end()

    # Find next 2-space-indented key after child (sibling), or end of parent block
    rest = parent_block[child_end_in_block:]
    next_sibling = re.search(r'(?m)^  \S', rest)
    if next_sibling:
        insert_in_block = child_end_in_block + next_sibling.start()
    else:
        insert_in_block = len(parent_block)

    absolute_insert = parent_start + insert_in_block
    return text[:absolute_insert] + new_block + text[absolute_insert:]

# ── Extract session fields ─────────────────────────────────────────────────

session_uuid = get_scalar(sess, 'session_id')
if not session_uuid:
    print("Error: could not extract session_id", file=sys.stderr)
    sys.exit(1)

created_at = get_scalar(sess, 'created_at')
date_str = created_at[:10] if created_at else datetime.now(timezone.utc).strftime('%Y-%m-%d')
intent = get_scalar(sess, 'intent') or 'general'
occasion = get_scalar(sess, 'occasion') or 'general'

# ── Idempotency check ──────────────────────────────────────────────────────

if f'session_uuid: {session_uuid}' in prefs:
    print("no_change: already present")
    sys.exit(0)

# ── 1. Wardrobe items_added → wardrobe categories ─────────────────────────

TYPE_MAP = {
    'suit':          'suits',
    'shirt':         'shirts',
    'dress-shirt':   'shirts',
    'polo':          'shirts',
    'henley':        'shirts',
    'trouser':       'trousers',
    'chino':         'trousers',
    'denim':         'trousers',
    'linen':         'trousers',
    'shoe':          'shoes',
    'oxford':        'shoes',
    'loafer':        'shoes',
    'derby':         'shoes',
    'chelsea':       'shoes',
    'boot':          'shoes',
    'blazer':        'outerwear',
    'sport-coat':    'outerwear',
    'jacket':        'outerwear',
    'overcoat':      'outerwear',
    'vest':          'outerwear',
    'belt':          'accessories',
    'tie':           'accessories',
    'pocket-square': 'accessories',
    'watch':         'accessories',
    'hat':           'accessories',
    'accessory':     'accessories',
    'other':         'accessories',
}

items_added = get_list_of_dicts(sess, 'items_added')

# Build lookup of existing wardrobe items for dedup
# Key: (category, colour.lower())
existing_keys = set()
for cat in ['suits', 'shirts', 'trousers', 'shoes', 'outerwear', 'accessories']:
    for item in get_list_of_dicts(prefs, cat):
        colour = (item.get('colour') or '').lower().strip()
        if colour:
            existing_keys.add((cat, colour))

for item in items_added:
    raw_type = (item.get('type') or '').lower().strip()
    category = TYPE_MAP.get(raw_type)
    if not category:
        continue

    colour = (item.get('colour') or '').lower().strip()
    if (category, colour) in existing_keys:
        continue  # already present — skip
    existing_keys.add((category, colour))

    # Build YAML block for this item (4-space indent = 2 for wardrobe + 2 for list)
    lines = []
    for k, v in item.items():
        if v and str(v).strip() not in ('~', '[]', ''):
            safe_v = str(v).replace('"', '\\"')
            lines.append(f'      {k}: "{safe_v}"')

    if not lines:
        continue

    item_yaml = '    - ' + lines[0].lstrip() + '\n'
    for l in lines[1:]:
        item_yaml += l + '\n'

    prefs = insert_under_nested_key(prefs, 'wardrobe', category, item_yaml)

# ── 2. Wardrobe items_updated → open_items (free-form strings) ────────────

items_updated_strs = get_list_of_strings(sess, 'items_updated')
# Also try dict form
items_updated_dicts = get_list_of_dicts(sess, 'items_updated')
update_notes = items_updated_strs[:]
for d in items_updated_dicts:
    note = d.get('notes') or str(d)
    if note:
        update_notes.append(note)

# ── 3. Recommendations → open_items ───────────────────────────────────────

recommendations = get_list_of_strings(sess, 'recommendations')

existing_open = get_list_of_dicts(prefs, 'open_items')
existing_open_items_text = set(o.get('item', '').lower() for o in existing_open)

new_open_items = ''
for rec in recommendations:
    if rec.lower() not in existing_open_items_text:
        safe_rec = rec.replace('"', '\\"')
        new_open_items += f'  - item: "{safe_rec}"\n    priority: medium\n    raised: {date_str}\n'
        existing_open_items_text.add(rec.lower())

for note in update_notes:
    note_clean = f"[update] {note}"
    if note_clean.lower() not in existing_open_items_text:
        safe_note = note_clean.replace('"', '\\"')
        new_open_items += f'  - item: "{safe_note}"\n    priority: low\n    raised: {date_str}\n'
        existing_open_items_text.add(note_clean.lower())

if new_open_items:
    prefs = insert_under_key(prefs, r'^open_items:', new_open_items)

# ── 4. Confirmed palette → palette.confirmed_palettes ─────────────────────

confirmed_palette_raw = get_list_of_strings(sess, 'confirmed_palette')
# Also try dict form (from retrieve-palette.sh output embedded in session)
confirmed_palette_dicts = get_list_of_dicts(sess, 'confirmed_palette')

palette_colors = []
for c in confirmed_palette_raw:
    if c:
        palette_colors.append({'hex': c})
for d in confirmed_palette_dicts:
    if d.get('hex'):
        entry = {'hex': d['hex']}
        if d.get('anchor'):
            entry['anchor'] = d['anchor']
        palette_colors.append(entry)

if palette_colors:
    color_lines = ''
    for c in palette_colors:
        color_lines += f'        - hex: "{c["hex"]}"\n'
        if c.get('anchor'):
            safe_anchor = c['anchor'].replace('"', '\\"')
            color_lines += f'          anchor: "{safe_anchor}"\n'

    palette_block = (
        f'    - session_date: {date_str}\n'
        f'      occasion: "{occasion.replace(chr(34), chr(92)+chr(34))}"\n'
        f'      colors:\n'
        f'{color_lines}'
    )
    prefs = insert_under_nested_key(prefs, 'palette', 'confirmed_palettes', palette_block)

# ── 5. Sessions index — append (idempotency already checked above) ─────────

topic = intent if intent else 'general'
session_entry = (
    f'  - session_uuid: {session_uuid}\n'
    f'    date: {date_str}\n'
    f'    topic: {topic}\n'
)
prefs = insert_under_key(prefs, r'^sessions:', session_entry)

# ── Write ──────────────────────────────────────────────────────────────────

with open(prefs_path, 'w') as f:
    f.write(prefs)

print("updated: preferences.yaml")
PYEOF

exit 0
