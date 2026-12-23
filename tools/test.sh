#!/usr/bin/env bash
# Runs Linux build and checks: Crystal specs, Pascal GUI smoke, examples.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKIP_BUILD=0
if [ "${1:-}" = "--skip-build" ]; then SKIP_BUILD=1; fi
if [ "$SKIP_BUILD" -eq 0 ]; then
    bash "$ROOT/tools/build.sh"
fi
bash "$ROOT/tools/test-crystal.sh"
bash "$ROOT/tools/test-nonogl-pascal.sh"
bash "$ROOT/tools/test-linux-input.sh"
bash "$ROOT/tools/test-linux-dialogs.sh"
bash "$ROOT/tools/test-examples.sh"
