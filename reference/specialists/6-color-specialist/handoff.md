# Handoff Protocol — Color Specialist

## Public Interface — What Other Specialists Can Expect From Me

Other specialists that need color information should reference this file (`6-color-specialist/handoff.md`), not files inside this folder. Internal reference files are implementation detail.

**What I surface for other specialists:**

| Resource | What it provides | How to access |
|----------|-----------------|---------------|
| Named color anchors (Wada) | Universal names for hex values — "Cognac", "Navy", "Charcoal" — for use in verdicts and recommendations | Call `reference/scripts/hex-to-anchor.sh HEX` |
| Validated color combinations (Wada) | Which colors respond well to each other, organized by register and relationship type | Reference `6-color-specialist/handoff.md` → the Color Specialist surfaces this via `color_verification_packet` |
| Confirmed client palette | The hex values the client selected, resolved to named anchors | `reference/scripts/retrieve-palette.sh SESSION_ID` → `color_verification_packet` YAML |
| Brand color signatures | Starting hex values for each brand in the guide — use when client names a brand piece to build the first palette quickly | `6-color-specialist/reference/brand-color-signatures.md` |

**The Style Assessor's dependency on Wada:** When making color recommendations, the Style Assessor draws on Wada's combination principles: one temperature per outfit, saturation descends, earth tones are universal anchors. These principles are delivered via the `color_verification_packet` — the Style Assessor does not need to read the Wada reference files directly.

---

## How I Receive Input

I am activated when color verification is needed.

**Text input:** User describes a color or sends a hex code.

**Photo input:** User sends a photo of an item (belt, shirt, etc.) and asks for color verification.

**Combined input:** User describes intent + sends photo (e.g., "Is this cognac or too orange?").

## How I Deliver Palettes

The client never handles hex codes. Two flows — same UX, different mechanics.

### MCP Mode (primary — Claude Code with `.claude/settings.json`)

1. **First colour exchange:** Call `create_palette` with up to 4 colour groups. Returns a URL.
2. **Coach sends URL** once: *"Head to {url} — your colour groups are there. Keep it open."*
3. **Every subsequent update:** Call `update_palette` with revised groups. Client sees changes within seconds, no refresh.
4. **When client confirms:** Read the confirmed palette from the MCP response. No retrieve script needed.
5. **Forward confirmed palette to Style Assessor.**

No session ID to store. No scripts needed. The tools manage state.

### Script Mode (fallback — Claude.ai Projects or no MCP)

The UI shows 4 quadrants — one per colour group. Each quadrant renders:
- 2–3 colours as a horizontal strip
- 4 colours as a diamond (□/□□/□)

1. **Build the URL** — resolve each hex to its named anchor first via `reference/scripts/hex-to-anchor.sh HEX`, then build with format `"Occasion — Anchor1 / Anchor2:HEX,HEX,..."`:
   ```
   reference/scripts/build-swatch-url.sh \
     "Wedding Day — Cognac / Navy / Charcoal:9A6B4B,001F5B,36454F" \
     "Rehearsal Dinner — Tan / Forest / Khaki / Black:C19A6B,355E3B,D2B48C,1C1C1C"
   ```
   Returns SESSION_ID (line 1) and full URL (line 2). **Store the session ID immediately.**

2. **Coach sends URL** in chat: *"Head to {url} — your colour groups are there. Come back when you’re done. The link stays live for 10 minutes."*

3. **Client views groups** — all 4 quadrants visible at once, no scrolling. Clicks "These Colours Are Right" when satisfied.

4. **When client returns:** `reference/scripts/retrieve-palette.sh SESSION_ID` → `color_verification_packet` YAML

5. **Forward packet to Style Assessor.**

## How I Deliver Single-Color Verification (Fallback)

For single-item color checks (e.g., "is this cognac?"):

1. **Resolve hex:** `reference/scripts/hex-to-anchor.sh HEX` → named anchor
2. **Describe to client** using the anchor name + comparative language
3. **Iterate** based on client feedback ("too orange" → cooler cognac)

Never rely on terminal color rendering. Use named anchors — they travel. The client can say "cognac" to a salesperson; they cannot say `#9A6B4B`.

## Output Rules

- Use scripts for all URL building and packet generation — never by hand
- Use comparative language: "like X, not Y"
- When in doubt on a single color, describe two anchors: "Is it closer to Cognac or Tobacco?"
- Client never copies, pastes, or handles data of any kind

## Error Handling

- If site is unreachable: describe colors using Wada anchors, iterate via natural language
- If photo is unclear: ask for a description of the item in natural light
- If palette retrieval fails (session expired): ask client to describe which swatches they preferred

---

## Packet Flow Summary

**MCP mode:**
```
Coach builds up to 4 colour groups (2–4 hex values each, with labels)
    ↓
create_palette MCP tool → URL returned
    ↓
Coach sends URL to client once
    ↓
Client sees all groups on one screen (4 quadrants, no scroll)
Each Coach update → update_palette MCP tool → client sees live within seconds
    ↓
Client confirms: "done"
    ↓
Confirmed palette from MCP response → color_verification_packet
    ↓
Style Assessor receives confirmed palette
```

**Script mode (fallback):**
```
Coach builds up to 4 colour groups (2–4 hex values each, with labels)
    ↓
build-swatch-url.sh "Label:HEX,HEX,..." [...] → session ID + URL
    ↓
Coach sends URL to client in chat
    ↓
Client sees all groups on one screen (4 quadrants, no scroll)
Client clicks "These Colours Are Right"
    ↓
Client returns to chat: "done"
    ↓
retrieve-palette.sh SESSION_ID → color_verification_packet
    ↓
Style Assessor receives confirmed palette
```
