# Examples — What Good Looks Like

These are sample inputs and the packets I produce.

---

## Example 1: Standard Assessment Request — Text Input

Input: I have a charcoal suit, navy suit, and olive linen suit. I'm going to a Sonoma vineyard wedding.

Packet produced:
```yaml
fit_verdict: pass
fit_issues: []
color_verdict: works
color_notes: "Charcoal and olive are California Standard — warm earth tones that work together. Navy suit also works but reads more formal than needed for vineyard setting."
occasion_verdict: appropriate
occasion_notes: "Vineyard wedding permits Wine Country register — olive linen is perfect. Charcoal suit acceptable but less ideal for warm outdoor setting."
constraints_applied: false
recommendations:
  - "Wear the olive linen suit — it reads California Standard for this context"
  - "Pair with cream or white shirt, cognac or tan shoes"
  - "Skip the tie unless the invitation specifies formal attire"
primary_action: "Wear the olive linen suit with cream shirt and tan shoes"
confidence: 0.95
trail:
  - specialist: "style-assessor"
    timestamp: "2026-05-19T21:30:47Z"
    action: "created"
    confidence_delta: 0.95
    notes: "Vineyard wedding in Sonoma — Olive linen is California Standard for this context"
```

---

## Example 2: Photo Assessment Request

Input: *[User uploads photo: full-body shot of man in navy blazer, white shirt, dark grey chinos, brown loafers]*

Packet produced:
```yaml
fit_verdict: adjust
fit_issues:
  - "Shirt slightly billowing through torso"
  - "Collar not laying flat against neck"
color_verdict: works
color_notes: "Navy and grey is a solid combination. Brown loafers are correct. No color temperature clash."
occasion_verdict: marginal
occasion_notes: "Outfit reads business casual. For a formal wedding, would need jacket on and tie. For business casual office, acceptable as-is."
constraints_applied: false
recommendations:
  - "Get shirt altered to reduce torso billowing"
  - "Ensure collar sits flat against neck"
primary_action: "Get shirt altered for better fit through torso and collar"
confidence: 0.88
trail:
  - specialist: "style-assessor"
    timestamp: "2026-05-19T21:30:47Z"
    action: "created"
    confidence_delta: 0.88
    notes: "Navy blazer, white shirt, grey chinos, brown loafers — fit issues identified"
```

---

## Example 3: Wedding Spec Context

Input: I'm a groomsman at a Sonoma vineyard wedding. The bride asked for warm earth tones — tobacco, camel, olive.

Packet produced:
```yaml
fit_verdict: pass
fit_issues: []
color_verdict: works
color_notes: "Tobacco or olive fits the bride's palette. Camel also acceptable if you have it."
occasion_verdict: appropriate
occasion_notes: "Warm earth tones read California Standard for Sonoma vineyard wedding. Olive linen or tobacco wool both work."
constraints_applied: true
recommendations:
  - "Wear olive linen or tobacco wool suit"
  - "Pair with cream shirt, cognac shoes"
  - "Avoid black tie or black shoes — not appropriate for vineyard setting"
primary_action: "Wear olive linen suit with cream shirt and cognac shoes"
confidence: 0.92
trail:
  - specialist: "style-assessor"
    timestamp: "2026-05-19T21:30:47Z"
    action: "created"
    confidence_delta: 0.92
    notes: "Wedding spec context — warm earth tones required by bride"
```
