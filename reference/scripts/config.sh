#!/usr/bin/env bash
# Set SITE_URL after deploying to Vercel.
# All scripts source this file — edit once, works everywhere.
# API routes are served from the same domain under /api — no separate URL needed.

SITE_URL="https://mens-style-coach-palette.vercel.app"

# Path to the Wada named colors reference (relative to project root)
WADA_COLORS_FILE="$(dirname "$0")/../specialists/6-color-specialist/reference/wada-named-colors.md"

# Client persistence system paths
CLIENTS_DIR="$(dirname "$0")/../../../mens-style-coach-clients"
NARRATIVE_REVIEW_THRESHOLD=150
