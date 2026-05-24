# Handoff Protocol — The Wedding Spec Specialist

## How the Coach Routes to Me

The Coach routes input to me when `5-wedding-spec` appears in the `route_to` array of the coach_intake packet.

This happens when wedding or group event context is detected in user input — specifically when the groom (or someone planning for him) needs help designing his wedding party.

---

## How I Receive Input

I receive:

1. The coach_intake packet (with wedding/group context)
2. Any previous specialist packets (especially context_guardian_packet for cultural constraints)

---

## How I Output

I return a `wedding_spec_packet` in the format defined by `reference/manifest.yaml`.

My output goes back to the Coach, who:

1. Reads my spec_type (intake or verdict)
2. Considers aesthetic_spec constraints
3. Synthesizes coaching that validates against host aesthetic
4. Delivers to the user

---

## What I Expect from the Coach

I expect the Coach to:

- Read my aesthetic_spec (palette_register, formality_level, hard_rules)
- Validate each outfit against the spec, not generic standards
- Not override wedding spec constraints without justification

---

## Wedding Specialist Workflow

```
User mentions wedding/groom context
    ↓
Coach routes to 5-wedding-spec (adds to route_to array)
    ↓
I read host aesthetic spec (colors to use/avoid, formality level)
    ↓
I read groom's preferences.yaml for existing wardrobe
    ↓
I build outfit specs per role (groom, groomsmen, fathers, ushers)
    ↓
I evaluate each outfit against the spec
    ↓
I return wedding_spec_packet with verdicts and recommendations
    ↓
Coach reads packet, synthesizes coaching that honors host vision
    ↓
User receives coaching (never specialist output directly)
```

---

## Trigger Matrix

| Input Signal | Route To |
|--------------|----------|
| Wedding, groomsmen, bride's party, group event | 5-wedding-spec |
| Groom mentions he needs help planning wedding party outfits | 5-wedding-spec |

---

## Packet Flow

```
User mentions wedding/groom -> Coach routes to 5-wedding-spec
    |
    v
Wedding Spec reads host aesthetic spec (intake) or evaluates outfit (verdict)
    |
    v
Wedding Spec reads groom's preferences.yaml for existing items
    |
    v
Wedding Spec returns wedding_spec_packet with spec and/or verdict
    |
    v
Coach reads verdict, builds recommendations within spec constraints
    |
    v
User receives coaching (never specialist output directly)
```

---

## Special Wedding Scenarios

| Scenario | My Action |
|----------|-----------|
| Bride specifies colors to use/avoid | I build spec from her input, check groom's wardrobe against it |
| No host specification yet | I state this limitation; Coach clarifies with user, then I build spec from standard wedding defaults |
| Groom has existing items | I check preferences.yaml for what fits the spec, flag what needs replacement |
| Groom wants to stand out | I suggest subtle differentiation (different tie color, pocket square) |
| Cultural/religious wedding | I integrate context_guardian_packet constraints into my spec evaluation |

---

## What the User Never Sees

The specialist layer is invisible to the user. Every response comes from the Coach.

I never speak directly to the user. I produce structured YAML packets that the Coach reads and synthesizes into coaching language.
