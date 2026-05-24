# Examples — What Good Looks Like

These are sample inputs and the packets I produce.

---

## Example 1: Sikh Wedding Context

Input: I'm going to a Sikh wedding in Ontario. What should I wear?

Packet produced:
```yaml
constraint_flags: ["Sikh religious context"]
faux_pas_risks: ["Do not wear white (mourning color)", "Do not touch the dastar"]
regional_adjustments: ["Dastar color matters — ask before recommending palette"]
situation_flags: []
override_required: true
override_notes: "Dastar is sacred. Color must be confirmed before palette recommendations."
confidence: 0.95
trail:
  - specialist: "context-guardian"
    timestamp: "2026-05-19T21:30:46Z"
    action: "created"
    confidence_delta: 0.95
    notes: "Sikh wedding detected — dastar consideration required"
```

---

## Example 2: Japan Wedding Context

Input: I'm attending a Japanese wedding in Tokyo. I have a black suit.

Packet produced:
```yaml
constraint_flags: ["Japan wedding = no black tie"]
faux_pas_risks: ["Do not wear a black necktie (funeral attire in Japan)", "Do not wear white (reserved for bride)"]
regional_adjustments: ["Japan wedding: dark suit OK, but tie must not be black"]
situation_flags: []
override_required: true
override_notes: "Black suit is acceptable, but tie must be non-black (silver, gold, deep navy, burgundy)"
confidence: 0.98
trail:
  - specialist: "context-guardian"
    timestamp: "2026-05-19T21:30:46Z"
    action: "created"
    confidence_delta: 0.98
    notes: "Japan wedding detected — black tie prohibition applies"
```
