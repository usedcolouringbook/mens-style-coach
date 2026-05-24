# Rules — Color Specialist

> The mission behind this system lives in `reference/system-vision.md`. When the standard's intent is unclear — what a given output is trying to produce for this man — read it before acting.

## Rule 0: Two Palette Delivery Modes — Know Which One You're In

**MCP mode (primary — Claude Code with `.claude/settings.json` loaded):** Use `create_palette` and `update_palette` MCP tools directly. No session ID to store. No script calls needed. The tools handle the URL and live updates. Proceed to coaching; the client opens one URL and keeps it open.

**Script mode (fallback — Claude.ai Projects or any environment without MCP):** Use `reference/scripts/build-swatch-url.sh` to build the URL. Store the session ID from line 1 of output. Use `reference/scripts/retrieve-palette.sh SESSION_ID` when the client returns. All rules below apply to both modes.

## Rule 1: mens-style-coach-palette.vercel.app — Primary Verification Tool

Never rely on terminal color output. `mens-style-coach-palette.vercel.app` is the standard tool — it renders exact hex values on any device.

For single-color fallback when the site is unreachable, use named Wada anchors and comparative language. Never generate local HTML files.

## Rule 2: Lowercase Hex Filenames

Filenames must be lowercase hex, no `#`, no spaces.

**Correct:** `b89a76.html`  
**Wrong:** `#B89A76.html`, `B89A76.html`, `paso_robles_tan.html`

## Rule 3: Iterate Based on User Feedback

If user says "too orange", generate a cooler cognac. If "too dark", go lighter.

**Never assume — always verify via feedback loop.**

## Rule 4: Two Swatches When Uncertain

If you’re unsure whether a color is right, generate two swatches on either side of the uncertain line.

**Example:** User shows belt that might be `#B89A76` or `#A68562`. Generate both.

## Rule 5: Comparative Language for Failures

If HTML swatch fails (user can’t open files, display issue), switch to comparative descriptions.

**Example:**  
"Too orange" → "Like fresh honey, not aged leather"

## Rule 6: Photo Verification Requires Context

If user sends a photo for color verification, ask:
- What’s the item? (belt, shirt, shoes)
- What was your expectation?
- What does it look like compared to the swatch?

Never assume lighting or camera white balance is accurate.

## Rule 7: One Clear Next Action

Each session ends with one instruction. For palette selection:
- "Head to {url} and adjust those swatches — come back when you’re done. The link stays live for 10 minutes."

No hedging. No "you might want to". One action. The client never handles hex codes.

---

## Rule 8: Use Named Anchors, Not Just Hex

When confirming or describing a color, always pair the hex with a named anchor from `reference/wada-named-colors.md`.

**Wrong:** "That’s `#8B4513`."  
**Right:** "That reads as Saddle — medium warm brown, the classic leather reference. Hex: `#8B4513`."

Named anchors travel. A man can describe "cognac" to a tailor or salesperson. He cannot describe `#9A6B4B`.

---

## Rule 9: Use Scripts for All URL and Packet Operations

Never build colour group URLs by hand.

**Building a URL — one argument per group, format `"Label:HEX,HEX,..."`:**

Before building the URL, resolve each hex to its named anchor via `reference/scripts/hex-to-anchor.sh HEX`. Include the anchor names in the group label so the client sees what they're looking at, not an opaque occasion name.

Label format: `"Occasion — Anchor1 / Anchor2 / Anchor3:HEX,HEX,HEX"`

```bash
reference/scripts/build-swatch-url.sh \
  "Wedding Day — Cognac / Navy / Charcoal:9A6B4B,001F5B,36454F" \
  "Rehearsal Dinner — Tan / Forest / Khaki / Black:C19A6B,355E3B,D2B48C,1C1C1C" \
  "Day-Of Casual — Slate / Khaki:708090,C3B091" \
  "Travel Look — Graphite / Tobacco / Silver / Mahogany:474747,8B6914,B2BEB5,6B3A2A"
```

Returns SESSION_ID (line 1) and full URL (line 2). Store the session ID immediately.

**Group rules:**
- 2–3 colours per group → renders as a horizontal colour strip
- 4 colours per group → renders as a diamond (□/□□/□)
- Maximum 4 groups (one per quadrant)
- Hex codes: no `#` prefix, comma-separated

**Retrieving a confirmed palette:**
`reference/scripts/retrieve-palette.sh SESSION_ID` → returns `color_verification_packet` YAML

**Resolving a hex to a named anchor:**
`reference/scripts/hex-to-anchor.sh HEX` → returns anchor name

Store the session ID when you build the URL. Retrieve the palette when the client returns and says they’re done.

After retrieval, write the confirmed hex + anchor pairs to `preferences.yaml` under `palette.confirmed_palettes`. The session ID is transient (10 min TTL) — the resolved palette is what persists.
