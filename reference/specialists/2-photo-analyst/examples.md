# Examples — What Good Looks Like

These are sample inputs and the packets I produce.

---

## Example 1: Worn Outfit Photo

Input: *[User uploads photo: navy blazer, white shirt with open collar, dark grey chinos, brown loafers]*

Packet produced:
```yaml
image_type: worn_outfit
fit_signals: ["Shoulder seam sits at edge of shoulder", "Jacket length covers seat", "Shirt slightly billowing through torso"]
color_palette: ["Navy", "White", "Dark grey", "Brown"]
occasion_signals: ["Business casual", "Office context implied"]
assessment_notes: "The outfit has strong bones — navy and grey is a solid combination, brown loafers are correct. Two fit issues to address: shirt billowing through torso and collar laying flat."
confidence: 0.88
trail:
  - specialist: "photo-analyst"
    timestamp: "2026-05-19T21:30:47Z"
    action: "created"
    confidence_delta: 0.88
    notes: "Navy blazer, white shirt, grey chinos, brown loafers — fit issues identified"
```
