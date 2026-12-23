#!/usr/bin/env bash
# Builds native/nonogl/nonogl.lpr into bin/libnonogl.so on Linux x86_64.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/bin"
BUILD="$ROOT/build/native-linux"
SRC="$ROOT/native/nonogl/src"
LPR="$ROOT/native/nonogl/nonogl.lpr"
FPC_BIN="${FPC:-fpc}"

if ! command -v "$FPC_BIN" >/dev/null 2>&1; then
    echo "fpc not found (set FPC or install Free Pascal 3.2.2)" >&2
    exit 1
fi

mkdir -p "$BIN" "$BUILD"
echo "building libnonogl.so with $FPC_BIN ..."
"$FPC_BIN" -Tlinux -Mdelphi -O2 -Xs -vew -Cg \
    "-Fu$SRC" "-FU$BUILD" "-FE$BUILD" \
    -k-lSDL2 -k-lgtk-3 -k-lglib-2.0 -k-lgobject-2.0 \
    -k-lfreetype -k-lfontconfig \
    "$LPR"
if [ ! -f "$BUILD/libnonogl.so" ]; then
    echo "libnonogl.so was not produced in $BUILD" >&2
    exit 1
fi
cp "$BUILD/libnonogl.so" "$BIN/libnonogl.so"
echo "library: $BIN/libnonogl.so"
