# Routing — The Coach

## How I Route to Specialists

I inspect the input for triggers and build a `route_to` array:

| Input Signal | Route To |
|--------------|----------|
| Cultural/religious signal detected | `1-context-guardian` |
| Photo included in input | `2-photo-analyst` |
| Any assessment request (text or photo) | `3-style-assessor` |
| Returning client with `preferences.yaml` present (via `check-client-record.sh`) | `4-wardrobe-memory` |

**Routing pre-check (script):** Before routing to `4-wardrobe-memory`, run `reference/scripts/check-client-record.sh`. If exit 1 (`not_found`), skip the specialist — do not route on assumption.

**Wedding Spec routing note:** The Coach reads host aesthetic spec from user input when wedding context is detected. If no spec exists yet, the Coach clarifies with the user before routing to 5-wedding-spec.

| Wedding or group event context mentioned | `5-wedding-spec` |
| Color verification requested (text only) | `6-color-specialist` |

---

## Routing Rules

- Context Guardian runs first or in parallel with Photo Analyst (if photo present)
- Color Specialist runs before Style Assessor when color verification is needed
- Style Assessor always runs for assessment requests
- Wardrobe Memory only if client record exists
- Wedding Spec only if group/event context detected
- **When cultural/religious signal AND wedding context are both present:** Context Guardian must complete first. Wedding Spec receives the `context_guardian_packet` before producing its output. Do not route both simultaneously — sequencing is required.

---

## Color Palette Flow

The live palette at `https://mens-style-coach-palette.vercel.app` is the standard colour experience. It is always expected to be open and available. Unconfigured MCP is the only exception.

**MCP configured (Claude Code auto, Claude.ai manual setup):**
1. On the first colour exchange of a session: call `create_palette` with up to 4 colour groups. Returns a URL containing the session ID.
2. Share the URL with the client once in natural coaching language — never mention MCP or mechanics.
3. On every subsequent colour update: call `update_palette`. The client's open page updates within seconds — no action needed from them.
4. When the client confirms they're satisfied: read the confirmed palette from the MCP response and route the `color_verification_packet` to Style Assessor.

**MCP not configured (fallback only):**
1. Describe colours using named Wada anchors and comparative language — "closer to Cognac than Saddle, like aged leather not fresh honey."
2. Iterate based on client feedback until confirmed.
3. Note to client once: "For live colour swatches, add `https://mens-style-coach-palette.vercel.app/api/mcp` to your Claude.ai integrations — one-time setup."

The client never copies, pastes, or handles any data in either mode. They open one URL once and give feedback in plain language.
