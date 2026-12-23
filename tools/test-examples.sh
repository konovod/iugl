#!/usr/bin/env bash
# Builds the minimal Crystal and Pascal examples against libnonogl.so.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/bin"
BUILD="$ROOT/build/examples-linux"
CRYSTAL_BIN="${CRYSTAL:-crystal}"
FPC_BIN="${FPC:-fpc}"

mkdir -p "$BUILD"
export CRYSTAL_LIBRARY_PATH="$BIN${CRYSTAL_LIBRARY_PATH:+:$CRYSTAL_LIBRARY_PATH}"
export CRYSTAL_PATH="$ROOT/src:$("$CRYSTAL_BIN" env CRYSTAL_PATH)"
"$CRYSTAL_BIN" build "$ROOT/examples/crystal/hello.cr" -o "$BUILD/hello-crystal"
"$CRYSTAL_BIN" build "$ROOT/examples/crystal/controls.cr" -o "$BUILD/controls-crystal"
"$CRYSTAL_BIN" build "$ROOT/examples/crystal/gallery.cr" -o "$BUILD/gallery-crystal"
if command -v "$FPC_BIN" >/dev/null 2>&1; then
    "$FPC_BIN" -Mobjfpc -Sh "-Fu$ROOT/pascal/nonogl" "-Fl$BIN" \
        "-FE$BUILD" "-FU$BUILD" "$ROOT/examples/pascal/hello.pas"
else
    echo "SKIP Pascal example: fpc not found"
fi
echo "examples build ok"
