#!/usr/bin/env bash
# Run by the Stop hook: typecheck, lint and test the web app.
set -euo pipefail
cd "$(dirname "$0")/../web"
npm run --silent typecheck
npm run --silent lint
npm test --silent
