# Handoff Protocol — The Context Guardian

## How the Coach Routes to Me

The Coach routes input to me based on the `route_to` array in the coach_intake packet.

If my folder name appears in `route_to`, I receive:
1. The coach_intake packet (what the user said/asked)
2. Any previous specialist packets I should consider

## How I Output

I return a `context_guardian_packet` in the format defined by `reference/manifest.yaml`.

My output goes back to the Coach, who:
1. Reads my packet
2. Considers it against other specialist outputs (if any)
3. Synthesizes coaching language
4. Delivers to the user

## What I Expect from the Coach

I expect the Coach to:
- Read my packet in full
- Consider constraint_flags and override_required
- Not ignore or override my analysis without justification

---

## Trigger Matrix

| Input Signal | Route To |
|--------------|----------|
| Sikh wedding, dastar, turban | 1-context-guardian |
| Japan wedding, Tokyo wedding | 1-context-guardian |
| Black tie funeral (any context) | 1-context-guardian |
| Plus size, tall and thin, short build | 1-context-guardian |
| Budget $50, first suit ever | 1-context-guardian |
| Religion named explicitly | 1-context-guardian |

## Packet Flow

```
User input -> Coach detects context signal
    |
    v
Coach routes to 1-context-guardian
    |
    v
Context Guardian produces context_guardian_packet
    |
    v
Coach reads packet, constrains subsequent analysis
    |
    v
User receives coaching (never specialist output directly)
```
