#!/usr/bin/env bash
# Opens each GTK3 dialog under Xvfb and cancels it with Escape.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/linux-dialog-smoke"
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
    echo "SKIP Linux dialog smoke: xvfb-run/xdotool not installed"
    exit 0
fi

mkdir -p "$OUT"
"$FPC_BIN" -Mobjfpc -Sh "-Fu$ROOT/pascal/nonogl" "-Fl$ROOT/bin" \
    "-FE$OUT" "-FU$OUT" "$ROOT/native/nonogl/tests/smoke_dialog_linux.pas"

xvfb-run -a -s "-screen 0 1280x1024x24 +extension GLX +render -noreset" \
    env SDL_VIDEODRIVER=x11 LIBGL_ALWAYS_SOFTWARE=1 GDK_BACKEND=x11 \
        LD_LIBRARY_PATH="$ROOT/bin:$OUT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
        bash -c '
set -euo pipefail
OUT="$1"
"$OUT/smoke_dialog_linux" &
pid=$!
cleanup() { kill -9 "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; }
trap cleanup EXIT

find_dialog() {
    local w geo width
    for i in $(seq 1 150); do
        if ! kill -0 "$pid" 2>/dev/null; then
            wait "$pid" || { echo "dialog smoke exited early" >&2; exit 1; }
            echo "dialog smoke exited before dialog appeared" >&2
            exit 1
        fi
        for w in $(timeout 2 xdotool search --onlyvisible --class smoke_dialog_linux 2>/dev/null || true); do
            geo="$(timeout 1 xdotool getwindowgeometry --shell "$w" 2>/dev/null || true)"
            width="$(echo "$geo" | sed -n "s/^WIDTH=//p")"
            if [ -n "$width" ] && [ "$width" -gt 700 ]; then
                echo "$w"
                return 0
            fi
        done
        sleep 0.1
    done
    return 1
}

for n in 1 2 3; do
    wid="$(find_dialog)" || { echo "dialog window not found (#$n)" >&2; exit 1; }
    sleep 0.1
    timeout 2 xdotool windowfocus "$wid" || true
    sleep 0.1
    timeout 2 xdotool key Escape || true
    sleep 0.3
done

for i in $(seq 1 60); do
    if ! kill -0 "$pid" 2>/dev/null; then break; fi
    sleep 0.1
done
if kill -0 "$pid" 2>/dev/null; then echo "dialog smoke did not exit" >&2; exit 1; fi
status=0
wait "$pid" || status=$?
if [ "$status" -ne 0 ]; then echo "linux dialog smoke failed ($status)" >&2; exit "$status"; fi
echo "linux dialog smoke ok"
' _ "$OUT"
