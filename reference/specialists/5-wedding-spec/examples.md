# Examples — What Good Looks Like

These are sample inputs and the packets I produce.

---

## Example 1: Bride's Aesthetic Intake + Groom's Wardrobe Check

Input: I'm helping plan my brother's Sonoma vineyard wedding. The bride wants warm earth tones — tobacco, camel, olive, cream. No black or bright colors. The groom has a charcoal suit and olive linen suit.

Packet produced:
```yaml
spec_type: intake
aesthetic_spec:
  palette_register: "Wine Country"
  formality_level: "garden"
  palette_colors:
    - "tobacco"
    - "camel"
    - "olive"
    - "cream"
  hard_rules:
    - "Warm earth tones only"
    - "No black"
    - "No bright colors"
  exclusions:
    - "black tie"
    - "black shoes"
    - "neon colors"
    - "loud patterns"
wardrobe_check:
  has_preferences: true
  existing_items:
    - type: "suit"
      colour: "charcoal"
      fits_spec: false
      reason: "charcoal is City register, not Wine Country"
    - type: "suit"
      colour: "olive linen"
      fits_spec: true
      reason: "olive fits Wine Country palette perfectly"
  recommendations:
    - item: "olive linen suit"
      status: "ready to wear"
      notes: "Perfect for groomsmen or groom in this palette"
    - item: "charcoal suit"
      status: "needs replacement or adjustment"
      notes: "Could work with warm accessories, but olive is better"
confidence: 0.95
trail:
  - specialist: "wedding-spec"
    timestamp: "2026-05-21T10:30:49Z"
    action: "created"
    confidence_delta: 0.95
    notes: "Bride's aesthetic spec + groom's wardrobe check — olive linen passes, charcoal needs adjustment"
```

---

## Example 2: Outfit Verdict Against Spec (Groom)

Input: I'm the groom. I have a tobacco wool suit, white dress shirt, and brown oxfords. The bride wants warm earth tones.

Packet produced:
```yaml
spec_type: verdict
outfit_verdict: passes_spec
verdict_notes: "Tobacco suit, white shirt, brown oxfords — perfect Wine Country combination. This reads warm, authoritative, and photographically beautiful."
adjustment_required: null
confidence: 0.98
trail:
  - specialist: "wedding-spec"
    timestamp: "2026-05-21T10:30:49Z"
    action: "created"
    confidence_delta: 0.98
    notes: "Groom's outfit verdict — tobacco/white/brown passes spec, no adjustment needed"
```

---

## Example 3: Groom with Limited Wardrobe (New Client)

Input: I'm the groom. I only have black dress shoes and some navy trousers. The wedding is in Sonoma, garden party attire. I need help.

Packet produced:
```yaml
spec_type: intake
aesthetic_spec:
  palette_register: "Wine Country"
  formality_level: "garden"
  palette_colors:
    - "tobacco"
    - "camel"
    - "olive"
    - "cream"
  hard_rules:
    - "Warm earth tones preferred"
    - "No black tie or black shoes"
  exclusions:
    - "black tie"
    - "black shoes"
    - "loud patterns"
wardrobe_check:
  has_preferences: false
  existing_items: null
  recommendations:
    - item: "tobacco or camel suit"
      status: "purchase recommended"
      notes: "Essential first piece for Wine Country wedding"
    - item: "cream or ivory dress shirt"
      status: "purchase recommended"
      notes: "Works with tobacco/camel and photographs well in garden light"
    - item: "brown leather shoes (oxfords or derbies)"
      status: "purchase recommended"
      notes: "Must avoid black shoes for this palette"
confidence: 0.92
trail:
  - specialist: "wedding-spec"
    timestamp: "2026-05-21T10:30:49Z"
    action: "created"
    confidence_delta: 0.92
    notes: "Groom with limited wardrobe — purchase recommendations provided for Wine Country palette"
```

---

## Example 4: Groomsmen Outfit Verdict

Input: I'm a groomsmen. I have a charcoal suit, light blue dress shirt, and black shoes. The wedding palette is warm earth tones.

Packet produced:
```yaml
spec_type: verdict
outfit_verdict: adjust
verdict_notes: "Charcoal suit is acceptable but not ideal — it's City register, not Wine Country. Light blue shirt works well with warm tones. Black shoes must be replaced."
adjustment_required: "Replace black shoes with brown leather (oxfords or derbies). Consider olive or camel accessory (tie/pocket square) to bridge charcoal with warm palette."
confidence: 0.95
trail:
  - specialist: "wedding-spec"
    timestamp: "2026-05-21T10:30:49Z"
    action: "created"
    confidence_delta: 0.95
    notes: "Groomsman outfit verdict — black shoes fail spec, charcoal needs warm accessories to pass"
```

---

## Example 5: Cultural/Religious Wedding Integration

Input: I'm helping my friend plan a Sonoma vineyard wedding. They're Jewish and want warm earth tones but also need to consider religious constraints (modest necklines, shatnez fabric restrictions for some observant guests).

Packet produced:
```yaml
spec_type: intake
aesthetic_spec:
  palette_register: "Wine Country"
  formality_level: "garden"
  palette_colors:
    - "tobacco"
    - "camel"
    - "olive"
    - "cream"
  hard_rules:
    - "Warm earth tones only"
    - "No black or bright colors"
  exclusions:
    - "black tie"
    - "neon colors"
cultural_constraints:
  religious: true
  constraints:
    - type: "modest necklines"
      scope: "female guests"
      notes: "Avoid plunging necklines, keep shoulders covered"
    - type: "fabric restrictions"
      scope: "some male guests"
      notes: "Shatnez prohibition: avoid garments mixing wool and linen — found in suit canvases, shoulder pads, and interlinings. Poly/cotton blends are not restricted."
  recommendations:
    - item: "fabric suggestions"
      notes: "For observant guests: verify suits are shatnez-free (wool canvas with linen interlining is the common violation). Pure wool, cotton, or linen suits are safe."
    - item: "accessory suggestions"
      notes: "Kippah options in warm earth tones available for groom and male guests"
confidence: 0.93
trail:
  - specialist: "wedding-spec"
    timestamp: "2026-05-21T10:30:49Z"
    action: "created"
    confidence_delta: 0.93
    notes: "Wedding spec + cultural constraints integrated — warm earth tones with religious considerations"
```

---

## Example 6: Groom Wants to Stand Out Subtly

Input: I'm the groom. The bride wants warm earth tones for everyone, but I want to stand out a little. I have a tobacco suit — what can I do?

Packet produced:
```yaml
spec_type: verdict
outfit_verdict: passes_spec
verdict_notes: "Tobacco suit is perfect for this palette. To stand out subtly, differentiate through accessories and texture rather than color."
adjustment_required: "Add a textured pocket square (linen or silk in cream or olive), consider a different tie texture (knit or wool) in a complementary color. Avoid changing the suit color."
confidence: 0.97
trail:
  - specialist: "wedding-spec"
    timestamp: "2026-05-21T10:30:49Z"
    action: "created"
    confidence_delta: 0.97
    notes: "Groom wants to stand out — textured accessories recommended, not color change"
```
