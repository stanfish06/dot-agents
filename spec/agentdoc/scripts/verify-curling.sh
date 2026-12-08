#!/usr/bin/env bash
# Check a fresh curling-dev clone with agentdoc, then run the mutation tests against it.
# CURLING_DEV_REPO and CURLING_DEV_DIR override the source and the clone location.
set -euo pipefail
cd "$(dirname "$0")/.."

repo="${CURLING_DEV_REPO:-stanfish06/curling-dev}"
dir="${CURLING_DEV_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/agentdoc/curling-dev}"

if [ -d "$dir/.git" ]; then
  git -C "$dir" pull --quiet --ff-only
else
  mkdir -p "$(dirname "$dir")"
  gh repo clone "$repo" "$dir" -- --quiet --depth 1
fi
echo "curling-dev at $(git -C "$dir" rev-parse --short HEAD) in $dir"

# curling-dev has no agentdoc.json; --lang turns on the en/zh pair checks
bun src/cli.ts check "$dir" --lang en,zh --walk || echo "check exit $? (warnings and OVER routes are listed above)"
CURLING_DEV="$dir" bun test test/curling.test.ts
