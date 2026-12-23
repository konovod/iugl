#!/usr/bin/env bash
# Builds and runs the Pascal wrapper smoke test under Xvfb with xdotool.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/nonogl-pascal-smoke"
FPC_BIN="${FPC:-fpc}"

if ! command -v "$FPC_BIN" >/dev/null 2>&1; then
    echo "fpc not found (set FPC or install Free Pascal 3.2.2)" >&2
    exit 1
fi
if [ ! -f "$ROOT/bin/libnonogl.so" ]; then
    echo "bin/libnonogl.so not found; run tools/build.sh first" >&2
    exit 1
fi
if ! command -v xvfb-run >/dev/null 2>&1 || ! command -v xdotool >/dev/null 2>&1; then
    echo "SKIP Pascal smoke: xvfb-run/xdotool not installed"
    exit 0
fi

mkdir -p "$OUT/assets"
"$FPC_BIN" -Mobjfpc -Sh "-Fu$ROOT/pascal/nonogl" "-Fl$ROOT/bin" \
    "-FE$OUT" "-FU$OUT" "$ROOT/pascal/nonogl/tests/smoke.pas"
cp "$ROOT/spec/fixtures/test.png" "$OUT/assets/test.png"
PNG="$OUT/smoke.png"
rm -f "$PNG"

xvfb-run -a -s "-screen 0 1280x1024x24 +extension GLX +render -noreset" \
    env SDL_VIDEODRIVER=x11 LIBGL_ALWAYS_SOFTWARE=1 \
        LD_LIBRARY_PATH="$ROOT/bin:$OUT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
        bash -c '
set -euo pipefail
OUT="$1"; PNG="$2"
"$OUT/smoke" "$PNG" &
pid=$!
cleanup() { kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; }
trap cleanup EXIT
wid=""
for i in $(seq 1 60); do
    if ! kill -0 "$pid" 2>/dev/null; then
        wait "$pid" || { echo "smoke exited early" >&2; exit 1; }
        echo "smoke exited before window appeared" >&2
        exit 1
    fi
    wid="$(xdotool search --onlyvisible --name "Nonogl Pascal smoke" 2>/dev/null | head -n 1 || true)"
    if [ -n "$wid" ]; then break; fi
    sleep 0.1
done
if [ -z "$wid" ]; then echo "smoke window not found" >&2; exit 1; fi
sleep 0.2
xdotool mousemove --window "$wid" 460 120
sleep 0.1
xdotool click 1
for i in $(seq 1 80); do
    if ! kill -0 "$pid" 2>/dev/null; then break; fi
    sleep 0.1
done
if kill -0 "$pid" 2>/dev/null; then echo "smoke did not finish" >&2; exit 1; fi
wait "$pid"
if [ ! -s "$PNG" ]; then echo "smoke did not produce a capture" >&2; exit 1; fi
echo "Pascal smoke ok"
' _ "$OUT" "$PNG"
