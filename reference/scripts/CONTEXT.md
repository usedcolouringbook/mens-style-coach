# Scripts — Context and Registry

Deterministic operations extracted from AI token budget. All scripts are Layer 60% (exact lookup/computation) unless noted. Configure `config.sh` once before using the color UI scripts.

---

## Setup

The palette API is live at `https://mens-style-coach-palette.vercel.app`. No deployment needed — `config.sh` is pre-configured with the correct URL.

---

## Quick Reference

| Script | Layer | Input | Output | Called by |
|--------|-------|-------|--------|-----------|
| `build-swatch-url.sh` | 60% | 1–4 hex values | Session ID + URL (2 lines) | 0-coach, 6-color-specialist |
| `retrieve-palette.sh` | 60% | Session ID | `color_verification_packet` YAML | 6-color-specialist |
| `hex-to-anchor.sh` | 60% | Single hex value | "Name — Description" | 6-color-specialist, 3-style-assessor |
| `check-client-record.sh` | 60% | Project dir (optional) | "exists:{uuid}" or "not_found" | 0-coach |
| `read-wardrobe.sh` | 60% | CLIENT_UUID + optional filter | Filtered client inventory YAML | 4-wardrobe-memory |
| `write-wardrobe.sh` | 60% | --type open_item + content + CLIENT_UUID + --confirm | "updated: preferences.yaml" | 4-wardrobe-memory (gate: --confirm required) |
| `create-client.sh` | 60% | --confirm | Client UUID (stdout) | 0-coach (new client intake) |
| `create-session.sh` | 60% | CLIENT_UUID | Session UUID + session file path (2 lines) | 0-coach (every session) |
| `parse-narrative.sh` | 60% | SESSION_YAML path | "appended" or "already_present" | 0-coach (post-session) |
| `update-preferences.sh` | 60% | SESSION_YAML + CLIENT_UUID | "updated: preferences.yaml" | 0-coach (post-session) |
| `check-narrative-length.sh` | 60% | CLIENT_UUID | "ok" (exit 0) or "review_needed" (exit 1) | 0-coach (returning client) |
| `archive-narrative.sh` | 60% | CLIENT_UUID + --confirm | Archive filename | 0-coach (after narrative review) |

---

## Script Descriptions

### `build-swatch-url.sh`
Generates a UUID session ID and builds a palette URL for the hosted color UI. **Not idempotent** — each call creates a new session. Store the session ID (line 1 of output) immediately; it is required for `retrieve-palette.sh`.

### `retrieve-palette.sh`
Fetches a client-confirmed palette from the Vercel palette API by session ID and outputs a `color_verification_packet` in YAML matching the schema in `reference/manifest.yaml`. **Idempotent** — GET only. Will fail with exit 1 if session has expired (10 min TTL).

### `hex-to-anchor.sh`
Looks up a hex value in `specialists/6-color-specialist/reference/wada-named-colors.md` and returns the named anchor with description. Exit 0 = match found; exit 1 = no match (still writes "Unknown — #HEX" to stdout). **Idempotent.**

### `check-client-record.sh`
File existence check only — no reads. Checks for `client-id.txt` in cwd, then verifies `preferences.yaml` exists in the client folder. Outputs `exists:{uuid}` (exit 0) or `not_found` (exit 1). **Idempotent.**

### `read-wardrobe.sh`
Reads `preferences.yaml` for the given CLIENT_UUID and outputs a filtered YAML block of wardrobe inventory, style profile, and open items. Use `--filter CATEGORY` to narrow output. **Idempotent** — read-only.

### `write-wardrobe.sh`
Appends an open item to `preferences.yaml` for the given CLIENT_UUID. Session notes go to `narrative-master.md` via `parse-narrative.sh` — not this script. **Not idempotent** — appends to lists; running twice appends twice. **Requires `--confirm` flag** (Constraint 11 gate for write operations). Without `--confirm`, runs in dry-run mode.

### `create-client.sh`
Creates a new persistent client folder under `mens-style-coach-clients/{uuid}/` with `preferences.yaml` (from template) and empty `narrative-master.md`. Writes UUID to `client-id.txt` in caller's cwd. **Not idempotent** — generates new UUID each call. **Requires `--confirm` flag.**

### `create-session.sh`
Creates a new `session-{uuid}.yaml` from template for an existing client. Fills `session_id`, `client_id`, `created_at` in-place. Outputs session UUID (line 1) and session file path (line 2). **Not idempotent** — each call creates a new file.

### `parse-narrative.sh`
Extracts the `narrative:` block from a session YAML and appends it to `narrative-master.md` with a session marker. Idempotency guard: if marker `<!-- session:{id} -->` already present, outputs `already_present` and exits without writing. **Idempotent.**

### `update-preferences.sh`
Merges session data (`wardrobe.items_added`, `wardrobe.items_updated`, `style_assessor` fields) into `preferences.yaml`. Wardrobe deduped by type+colour; style profile last-write wins; open items and session index append-only. **Idempotent** — session UUID in index prevents duplicate entries.

### `check-narrative-length.sh`
Counts lines in `narrative-master.md` against `$NARRATIVE_REVIEW_THRESHOLD` (default: 150). Outputs `ok` (exit 0) or `review_needed` (exit 1). **Idempotent** — read-only.

### `archive-narrative.sh`
Renames `narrative-master.md` to `narrative-preference-summary-{n}.md` (incrementing) and creates a fresh empty `narrative-master.md`. **Not idempotent** — renames file. **Requires `--confirm` flag.**

---

## Exit Code Contract (all scripts)

| Code | Meaning |
|------|---------|
| 0 | Success — output written to stdout |
| 1 | Failure — error written to stderr, nothing to stdout |
| 2 | Usage error — `--help` text written to stderr |

---

## Known Path Couplings (Constraint 14)

Scripts require concrete file paths to operate — unlike routing documents, scripts cannot navigate via CONTEXT.md interfaces. The following direct path references are intentional and documented here per Constraint 14:

| Script | Coupled path | Reason |
|--------|-------------|--------|
| `config.sh` | `specialists/6-color-specialist/reference/wada-named-colors.md` | `hex-to-anchor.sh` must grep a specific file; no stable script-callable interface exists for this lookup |
| `config.sh` | `../mens-style-coach-clients/` | All persistence scripts resolve the client folder relative to project root via `CLIENTS_DIR` |

**Maintenance note:** If `6-color-specialist/reference/` is reorganized, update `WADA_COLORS_FILE` in `config.sh`. If the clients folder is moved, update `CLIENTS_DIR` in `config.sh`.

---

## What Is NOT Scripted (and Why)

These operations remain in the AI layer by design:

| Operation | Why it stays in AI |
|-----------|-------------------|
| Routing classification (detect intent from text) | Requires NLU — natural language is unstructured |
| Constraint detection (identify cultural signals) | Requires NLU — "Sikh wedding" must be understood, not just matched |
| Fit verdict from natural language description | Requires visual judgment or interpretation of subjective descriptions |
| Occasion appropriateness verdict | Requires context integration across multiple signals |
| Coaching language synthesis | Requires judgment, tone calibration, personalization |
| Wedding spec intake from conversation | Requires NLU to extract structured spec from free-form input |
