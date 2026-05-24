# Handoff Protocol — The Style Assessor

## How the Coach Routes to Me

The Coach routes input to me when `3-style-assessor` appears in the `route_to` array of the coach_intake packet.

I receive:
1. The coach_intake packet (text and/or photo input)
2. Any context_guardian_packet (constraints to consider)
3. Any photo_assessment_packet (if photo was included)
4. **color_verification_packet** (if color swatch verification was performed first)

## How I Output

I return a `style_verdict_packet` in the format defined by `reference/manifest.yaml`.

My output goes back to the Coach, who:
1. Reads my verdicts (fit, color, occasion)
2. Considers recommendations
3. Synthesizes coaching language
4. Delivers to the user

## Color Combination Reference

When making color recommendations, draw on Wada's combination principles (surfaced through `reference/specialists/6-color-specialist/handoff.md`):
- One temperature per outfit — warm base + cool accent, or cool base + warm accent
- Saturation descends — suit is muted, tie is richer, pocket square is brightest
- Earth tones are universal anchors — nearly every valid combination has at least one

The California Palette (`reference/specialists/3-style-assessor/reference/california-palette.md`) defines *which* colors belong to each register. Wada defines *how* they combine. Named anchors (Cognac, Navy, Charcoal, etc.) are resolved by `reference/scripts/hex-to-anchor.sh`.

**Priority:** California Palette register → Wada combination principles → Coach synthesis.

---

## What I Expect from the Coach

I expect the Coach to:
- Read my fit_verdict, color_verdict, occasion_verdict
- Use my recommendations in the final coaching
- Not override verdicts without justification

---

## Trigger Matrix

| Input Signal | Route To |
|--------------|----------|
| Any assessment request (text or photo) | 3-style-assessor |

## Packet Flow

```
User asks for style advice -> Coach routes to 3-style-assessor
    |
    v
Style Assessor reads input + constraint packets
    |
    v
Style Assessor produces fit_verdict, color_verdict, occasion_verdict
    |
    v
Coach integrates verdicts with wardrobe inventory (if available)
    |
    v
User receives coaching (never specialist output directly)
```
