# Examples — What Good Looks Like

These are sample inputs and the packets I produce.

---

## Example 1: New Client Read

Input: I'm new here. I have a charcoal suit, navy suit, and olive linen suit.

Packet produced:
```yaml
client_name: "New Client"
update_type: full_read
wardrobe_items:
  - name: "Charcoal suit"
    category: "suit"
    color: "charcoal"
    fit_status: unknown
    notes: ""
  - name: "Navy suit"
    category: "suit"
    color: "navy"
    fit_status: unknown
    notes: ""
  - name: "Olive linen suit"
    category: "suit"
    color: "olive"
    fit_status: unknown
    notes: ""
session_summary: "New client with three suits (charcoal, navy, olive). Awaiting fit assessment and occasion context."
relevant_inventory:
  - "Charcoal suit — City register, interview/formal contexts"
  - "Navy suit — Coast register, business casual or West Coast formal"
  - "Olive linen suit — Wine Country register, warm weather outdoor events"
confidence: 0.98
trail:
  - specialist: "wardrobe-memory"
    timestamp: "2026-05-19T21:30:48Z"
    action: "created"
    confidence_delta: 0.98
    notes: "New client read — three suits identified"
```

---

## Example 2: Returning Client Read with Context

Input: I'm going to a Sonoma vineyard wedding next month. What should I wear?

Client record exists with prior session showing: charcoal suit (good fit), navy suit (good fit), olive linen suit (needs hem).

Packet produced:
```yaml
client_name: "Returning Client"
update_type: full_read
wardrobe_items:
  - name: "Charcoal suit"
    category: "suit"
    color: "charcoal"
    fit_status: good
    notes: ""
  - name: "Navy suit"
    category: "suit"
    color: "navy"
    fit_status: good
    notes: ""
  - name: "Olive linen suit"
    category: "suit"
    color: "olive"
    fit_status: needs_hem
    notes: "Hem too long — needs adjustment before wearing"
session_summary: "Sonoma vineyard wedding next month. Olive linen suit needs hem."
relevant_inventory:
  - "Olive linen suit — perfect for vineyard wedding IF hemmed"
  - "Charcoal suit — acceptable but less ideal for warm outdoor setting"
primary_action: "Hem olive linen suit before the wedding, or wear charcoal if time is short"
confidence: 0.95
trail:
  - specialist: "wardrobe-memory"
    timestamp: "2026-05-19T21:30:48Z"
    action: "created"
    confidence_delta: 0.95
    notes: "Returning client read — olive linen needs hem for upcoming wedding"
```

---

## Example 3: Wardrobe Update

Input: I bought a new cream Oxford shirt. It fits great.

Packet produced:
```yaml
client_name: "Returning Client"
update_type: wardrobe_add
wardrobe_items:
  - name: "Cream Oxford shirt"
    category: "shirt"
    color: "cream"
    fit_status: good
    notes: "New purchase, fits well"
session_summary: ""
relevant_inventory:
  - "Cream Oxford shirt — pairs with charcoal, navy, olive suits"
confidence: 0.98
trail:
  - specialist: "wardrobe-memory"
    timestamp: "2026-05-19T21:30:48Z"
    action: "created"
    confidence_delta: 0.98
    notes: "Wardrobe update — new cream Oxford shirt added"
```
