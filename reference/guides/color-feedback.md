# Color Feedback Protocol

## Purpose
Enable fast, accurate color exchange between user and Coach in CLI environments where terminal rendering is unreliable.

## Primary Method — mens-style-coach-palette.vercel.app

`mens-style-coach-palette.vercel.app` is the standard verification tool. The client never handles hex codes.

### Flow

1. Resolve each hex to its named anchor: `reference/scripts/hex-to-anchor.sh HEX`
2. Build the URL with anchor names in group labels: `reference/scripts/build-swatch-url.sh "Occasion — Anchor1 / Anchor2:HEX,HEX"`
3. Send URL to client: *"Head to {url} — your colour groups are there. Come back when you're done. The link stays live for 10 minutes."*
4. When client returns: `reference/scripts/retrieve-palette.sh SESSION_ID` → `color_verification_packet` YAML
5. Write confirmed palette to `preferences.yaml` under `palette:` (hex + anchor pairs)

### Example Exchange

**User:** "The belt is more orange than this swatch."

**Coach:**  
I've loaded a warmer version at {palette_url} — shifted toward Raw Umber, cooler than fresh cognac. Tell me if that's closer.

---

## Fallback — Named Anchor Descriptions

When the palette site is unreachable or the client can't open links:

- Never describe colors by hex code
- Use named Wada anchors: "Is it closer to Cognac or Tobacco?"
- Iterate via comparative language: "too orange" → "like fresh honey, not aged leather"

## Tools for Hex Identification (User Side)

| Tool | Command |
|------|---------|
| macOS Color Picker | `screencapture -i` → click color |
| Linux GColor2 | `gcolor2` |
| Windows Snipping Tool | ALT+PrintScreen → pick color |

Coach never assumes — always verifies via user feedback loop.
