# Handoff Protocol — The Wardrobe Memory

## How the Coach Routes to Me

The Coach routes input to me when `4-wardrobe-memory` appears in the `route_to` array of the coach_intake packet.

This happens only when a client_record.yaml file exists in the project directory.

I receive:
1. The coach_intake packet (what the user said/asked)
2. Any previous specialist packets

## How I Output

I return a `client_record_packet` in the format defined by `reference/manifest.yaml`.

My output goes back to the Coach, who:
1. Reads my relevant_inventory (items from existing record)
2. Considers session_summary (if this is an update)
3. Synthesizes coaching using available wardrobe data
4. Delivers to the user

## What I Expect from the Coach

I expect the Coach to:
- Read my relevant_inventory and use it in recommendations
- Not re-ask about items already recorded unless context changed
- Update the client_record.yaml at session end with new information

---

## Trigger Matrix

| Input Signal | Route To |
|--------------|----------|
| Returning client with preferences.yaml present (via check-client-record.sh) | 4-wardrobe-memory |

## Script Operations

File I/O is deterministic — use scripts, not AI generation. All script calls require CLIENT_UUID.

| Operation | Script | Notes |
|-----------|--------|-------|
| Check record exists | `reference/scripts/check-client-record.sh` | Called by Coach before routing here |
| Read full inventory | `reference/scripts/read-wardrobe.sh CLIENT_UUID [--filter CATEGORY]` | Use `--filter CATEGORY` to narrow |
| Append session note | `reference/scripts/write-wardrobe.sh --type session_note --content "..." CLIENT_UUID [--confirm]` | Gate: --confirm required |
| Append open item | `reference/scripts/write-wardrobe.sh --type open_item --content "..." CLIENT_UUID [--confirm]` | Gate: --confirm required |

AI judgment handles: deciding what is relevant to the current session, synthesizing inventory with coaching recommendations.

## Packet Flow

```
Coach calls reference/scripts/check-client-record.sh → "exists" → routes here
    |
    v
reference/scripts/read-wardrobe.sh [--filter category] → filtered inventory YAML
    |
    v
Wardrobe Memory (AI) identifies relevant_inventory for current session
    |
    v
Coach builds recommendations from existing inventory
    |
    v
At session end: reference/scripts/write-wardrobe.sh --confirm → appends to record
```
