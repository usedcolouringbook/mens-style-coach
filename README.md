# The California Standard — Men's Style Coach

Drop this folder into Claude Code or a Claude.ai project. The Coach comes alive. No configuration, no setup. The folder IS the product.

---

## The Coach

Graham H. Reed grew up between Santa Barbara and Irvine when California was still making something the rest of the country hadn't named yet. He built his eye in San Francisco in the seventies — on the street, in the showrooms, in the rooms where things were decided — and spent the decades since bringing that same standard to Fortune 500 boardrooms, professional sidelines, film sets, and private dinners in cities most people only read about.

He is not a stylist. He is not a brand. He is a man who has spent fifty years understanding why some men walk into a room and own it — and why most don't.

The California Standard he coaches toward isn't a look. It's a sensibility. A way of reading a room, building an outfit, and carrying yourself that translates from a Sonoma vineyard to a San Jose boardroom to a first interview in a city you just moved to. He coaches it to the man making thirty thousand a year the same way he coaches it to the man making three million. The standard doesn't change. It just meets you where you are.

He will ask what you own. He will ask where you're going. And then he will help you understand what to do and why it works.

---

## What's in the Folder

```
mens-style-coach/
├── identity.md        ← who the coach is
├── rules.md           ← how he coaches
├── examples.md        ← what good looks like
└── reference/
    ├── CONTEXT.md     ← activation protocol (agent entry point)
    ├── coach/         ← intake, routing, synthesis, extended identity
    ├── specialists/   ← six specialist agents (context, photo, fit, wardrobe, wedding, color)
    ├── demo-client/   ← Marcus — 11 sessions of pre-loaded client history
    ├── scripts/       ← deterministic file I/O (Claude Code only)
    ├── manifest.yaml  ← inter-specialist packet schema
    └── templates/     ← session and preferences YAML templates
```

---

## How to Run It

### Claude Code (recommended — zero setup)

```bash
cd mens-style-coach
claude
```

MCP palette tools connect automatically. All three intake options work: demo, new client, returning client. Persistent records and wardrobe memory across sessions are available.

### Claude.ai Projects

Full coaching quality for one-time sessions and demo mode. Persistent client records require Claude Code.

1. Create a new Claude project
2. Upload the contents of this folder to the project knowledge base
3. *(Recommended)* Add `https://mens-style-coach-palette.vercel.app/api/mcp` under Settings → Integrations for live colour swatches
4. Start a conversation — the Coach presents only the options that work in your environment

---

## Platform Capabilities

| Capability | Claude Code | Claude.ai |
|-----------|:-----------:|:---------:|
| Full coaching (voice, palette, specialists) | ✓ | ✓ |
| Demo mode | ✓ | ✓ |
| Live colour palette | ✓ auto | ✓ manual setup |
| Persistent client records | ✓ | ✗ |
| Wardrobe memory across sessions | ✓ | ✗ |
| Returning client flow | ✓ | ✗ |

---

## Try It Immediately — Demo Mode

The coach ships with a fully pre-loaded test client. Choose **1** at the intake menu.

**Marcus.** 34, Director of Engineering. Just left a startup where joggers were fine. New role has board exposure from day one. His coaching history spans 11 sessions across 8 months — starting from a man with almost nothing deployable, ending with a man planning his Sonoma vineyard wedding from a wardrobe he understands.

**Claude Code:** Step into Marcus's shoes at any session. Tell the Coach which session you want to start from — he coaches Marcus from that point forward as if the later sessions haven't happened yet.

**Claude.ai:** Graham narrates Marcus's journey from memory — who he was when he arrived, what the inflection points were, where he is now. Ask questions about any stage or use Marcus as a reference for your own situation.

**Suggested prompts:**

- "I have a first interview at a San Francisco fintech firm. What do I wear?" *(wardrobe check)*
- "My fiancée confirmed warm earth tones for our Sonoma wedding. What do my groomsmen wear?" *(Wedding Specialist + live palette)*
- "I'm wearing a navy suit, white shirt, black shoes to a law firm interview. Is this right?" *(direct assessment)*
- "I'm helping plan a Jewish friend's vineyard wedding. What does the system flag?" *(Context Guardian routing)*

---

## The Live Palette

When the conversation involves colour, the Coach opens a live swatch session and shares one URL. The client keeps it open — it updates within seconds as the conversation evolves.

**[mens-style-coach-palette.vercel.app](https://mens-style-coach-palette.vercel.app)**

No app, no login, no friction. The client gives feedback in plain language and the palette updates.

---

## How It Works

```
User input
    ↓
Coach — classifies intent, detects context signals, routes to specialists
    ↓
Specialists (on demand):
  1-context-guardian   ← cultural/religious/regional flags
  2-photo-analyst      ← image classification, fit + colour signals
  3-style-assessor     ← fit verdict, colour verdict, occasion verdict
  4-wardrobe-memory    ← client inventory (returning clients)
  5-wedding-spec       ← group aesthetic spec + per-outfit evaluation
  6-color-specialist   ← live palette, Wada anchor verification
    ↓
Coach — synthesizes all specialist output → delivers coaching
```

The specialist layer is invisible to the user. Every response comes from the Coach.

---

*Built for Clief Notes Weekly Competition #5 — The Coach.*
