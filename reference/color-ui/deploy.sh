#!/usr/bin/env bash
# Deploy color UI + palette API to Vercel
# Prerequisites: npm install -g vercel && vercel login
# Before first deploy: cd ../../../mens-style-coach-palette && vercel link

set -euo pipefail
cd "$(dirname "$0")/../../../../mens-style-coach-palette"
vercel --prod
