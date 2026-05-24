# Handoff Protocol — The Photo Analyst

## How the Coach Routes to Me

The Coach routes input to me when `2-photo-analyst` appears in the `route_to` array of the coach_intake packet.

I receive:
1. The coach_intake packet (with photo_included=true)
2. Any context_guardian_packet (constraints to consider)

## How I Output

I return a `photo_assessment_packet` in the format defined by `reference/manifest.yaml`.

My output goes back to the Coach, who:
1. Reads my packet
2. Combines it with other specialist outputs (if any)
3. Synthesizes coaching language
4. Delivers to the user

## What I Expect from the Coach

I expect the Coach to:
- Read my image_type classification
- Consider fit_signals and color_palette in recommendations
- Not override my visual assessment without new evidence

---

## Trigger Matrix

| Input Signal | Route To |
|--------------|----------|
| Photo uploaded (any type) | 2-photo-analyst |

## Packet Flow

```
User uploads photo -> Coach routes to 2-photo-analyst
    |
    v
Photo Analyst classifies image type (worn_outfit / inspiration / single_piece)
    |
    v
Photo Analyst extracts fit_signals, color_palette, occasion_signals
    |
    v
Coach reads packet, integrates with other specialist outputs
    |
    v
User receives coaching (never specialist output directly)
```
