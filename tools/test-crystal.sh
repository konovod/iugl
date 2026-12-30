#!/usr/bin/env bash
# Runs the headless Crystal specs against bin/libiugl.so (no display needed).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/bin"
CRYSTAL_BIN="${CRYSTAL:-crystal}"

if ! command -v "$CRYSTAL_BIN" >/dev/null 2>&1; then
    echo "crystal not found (set CRYSTAL or install Crystal)" >&2
    exit 1
fi
if [ ! -f "$BIN/libiugl.so" ]; then
    echo "bin/libiugl.so not found; run tools/build.sh first" >&2
    exit 1
fi
export CRYSTAL_LIBRARY_PATH="$BIN${CRYSTAL_LIBRARY_PATH:+:$CRYSTAL_LIBRARY_PATH}"
export CRYSTAL_PATH="$ROOT/src:$("$CRYSTAL_BIN" env CRYSTAL_PATH)"
export LD_LIBRARY_PATH="$BIN${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PATH="$BIN:$PATH"
export IUGL_HEADLESS=1
cd "$ROOT"
"$CRYSTAL_BIN" spec spec/reactive_spec.cr spec/scroll_spec.cr spec/defaults_spec.cr spec/controls_spec.cr spec/shape_spec.cr spec/edit_spec.cr --no-color
