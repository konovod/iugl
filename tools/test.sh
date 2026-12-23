#!/usr/bin/env bash
# Runs Linux build and checks: Crystal specs, Pascal GUI smoke, examples.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKIP_BUILD=0
if [ "${1:-}" = "--skip-build" ]; then SKIP_BUILD=1; fi
if [ "$SKIP_BUILD" -eq 0 ]; then
    "$ROOT/tools/build.sh"
fi
"$ROOT/tools/test-crystal.sh"
"$ROOT/tools/test-nonogl-pascal.sh"
"$ROOT/tools/test-linux-input.sh"
"$ROOT/tools/test-linux-dialogs.sh"
"$ROOT/tools/test-examples.sh"
