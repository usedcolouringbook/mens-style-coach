#!/usr/bin/env python3
"""
validate-client-record.py — The California Standard
Scope: structure and values — indentation, required keys, allowed values, date formats.
Single-pass. No external dependencies.

As validation needs grow, add scripts alongside this one and chain them in run-checks.sh.
Each script covers one concern. This one does not need to grow.

Usage:
    python3 validate-client-record.py path/to/preferences.yaml
    python3 validate-client-record.py  # looks for preferences.yaml in cwd
"""

import sys, re
from pathlib import Path

# ── Schema ────────────────────────────────────────────────────────────────────

TOP_LEVEL = {"client","wardrobe","style_profile","palette",
             "brands","preferences","open_items","sessions"}

REQUIRED_SUBS = {
    "client":        {"client_id","first_session"},
    "style_profile": {"vocabulary_level","confidence","budget",
                      "fashion_identity","default_register"},
    "palette":       {"resonates","avoid"},
    "brands":        {"owns","responds_to","dislikes"},
    "preferences":   {"likes","dislikes","meaningful"},
    "wardrobe":      {"suits","shirts","trousers","shoes","outerwear","accessories"},
}

ALLOWED = {
    "vocabulary_level": {"general","informed","technical"},
    "confidence":       {"uncertain","calibrating","instincts","experienced"},
    "budget":           {"limited","moderate","open","not-stated"},
    "fashion_identity": {"blank-slate","classic-safe","building","developed"},
    "default_register": {"safe","building","ceiling-ready"},
    # topic is free-form in session index — no controlled vocabulary
    "priority":         {"high","medium","low"},
    "status":           {"wearable","needs-alteration","unresolved"},
    "condition":        {"good","worn","needs-polish","unresolved"},
    "break":            {"full","half","no-break","unresolved"},
    "cut":              {"slim","regular","relaxed","unknown"},
    "resonates":        {"city","forest-valley","coast","wine-country"},
    "avoid":            {"city","forest-valley","coast","wine-country"},
}

DATE_KEYS  = {"first_session","date","raised"}
DATE_RE    = re.compile(r"^\d{4}-\d{2}-\d{2}$")
KEY_RE     = re.compile(r"^(\s*)(?:-\s+)?([a-zA-Z_]+)\s*:(.*)")

# ── Single-pass validation ────────────────────────────────────────────────────

def validate(lines):
    errors, warnings = [], []
    err  = lambda n, m: errors.append(f"  ERROR  [line {n:>4}]  {m}")
    warn = lambda n, m: warnings.append(f"  WARN   [line {n:>4}]  {m}")

    found_top   = set()
    found_subs  = {}          # section -> set of sub-keys seen
    section     = None
    prev_indent = 0
    name        = None
    sessions    = 0

    for n, raw in enumerate(lines, 1):
        # Skip blank lines and full-line comments
        stripped = raw.rstrip()
        clean    = stripped.split("#")[0].rstrip()  # drop inline comment
        if not clean.strip():
            continue

        # Tab check
        if "\t" in raw:
            err(n, "Tab found — YAML requires spaces only"); continue

        indent = len(clean) - len(clean.lstrip())

        # Indentation must be multiple of 2
        if indent % 2:
            err(n, f"Indentation is {indent} spaces — must be a multiple of 2")
            continue

        # No jump of more than one level deeper
        if indent > prev_indent + 2:
            err(n, f"Indentation jumps from {prev_indent} to {indent} — missing level")

        prev_indent = indent

        # Extract key and value
        m = KEY_RE.match(clean)
        if not m:
            continue
        key = m.group(2)
        val = m.group(3).strip().strip('"').strip("'")

        # ── Top-level section ─────────────────────────────────────────────────
        if indent == 0:
            section = key
            found_top.add(key)
            if key not in found_subs:
                found_subs[key] = set()

        # ── Sub-key at depth 2 ────────────────────────────────────────────────
        elif indent == 2 and section:
            found_subs.setdefault(section, set()).add(key)

            # client.client_id must have a value
            if section == "client" and key == "client_id" and not val:
                err(n, "client.client_id is required")
            if section == "client" and key == "first_session" and not val:
                err(n, "client.first_session is required")
            if section == "client" and key == "client_id" and val and name is None:
                name = val

        # ── Session count (for summary line) ─────────────────────────────────
        if key == "date" and section == "sessions" and indent == 2:
            sessions += 1

        # ── Allowed value check ───────────────────────────────────────────────
        if val and val not in ("~", "null") and key in ALLOWED and val not in ALLOWED[key]:
            err(n, f"'{key}: {val}' — allowed: {', '.join(sorted(ALLOWED[key]))}")

        # ── Date format check ─────────────────────────────────────────────────
        if val and key in DATE_KEYS and not DATE_RE.match(val):
            err(n, f"'{key}: {val}' — expected YYYY-MM-DD")

    # ── Post-pass: required keys ──────────────────────────────────────────────
    for key in TOP_LEVEL:
        if key not in found_top:
            errors.append(f"  ERROR  [     ]  Missing required section: '{key}'")

    for section, required in REQUIRED_SUBS.items():
        present = found_subs.get(section, set())
        for key in required - present:
            errors.append(f"  ERROR  [     ]  '{section}' missing sub-key: '{key}'")

    return errors, warnings, name or "unknown", sessions

# ── Entry point ───────────────────────────────────────────────────────────────

def main():
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("preferences.yaml")
    if not path.exists():
        print(f"ERROR: not found — {path}"); sys.exit(1)

    lines = path.read_text(encoding="utf-8").splitlines()
    if not any(l.strip() and not l.strip().startswith("#") for l in lines):
        print("PASS (empty record)"); sys.exit(0)

    print(f"Validating {path.name} ...\n")
    errors, warnings, name, sessions = validate(lines)

    if errors:
        print(f"FAIL — {len(errors)} error(s)\n")
        print("\n".join(errors))
        if warnings:
            print(); print("\n".join(warnings))
        print("\nFix errors before loading the record.")
        sys.exit(1)
    elif warnings:
        print(f"PASS with warnings — {name}\n")
        print("\n".join(warnings))
        sys.exit(0)
    else:
        print(f"PASS — client_id={name}, {sessions} session(s) on record")
        print("Record is clean. Ready to load.")

if __name__ == "__main__":
    main()
