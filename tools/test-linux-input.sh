#!/usr/bin/env bash
# Integration test for Linux SDL input: text input, editing keys, wheel,
# window resize and close request, driven by xdotool under Xvfb.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/linux-input-smoke"
FPC_BIN="${FPC:-fpc}"

if ! command -v "$FPC_BIN" >/dev/null 2>&1; then
    echo "fpc not found (set FPC or install Free Pascal 3.2.2)" >&2
    exit 1
fi
if [ ! -f "$ROOT/bin/libiugl.so" ]; then
    echo "bin/libiugl.so not found; run tools/build.sh first" >&2
    exit 1
fi
if ! command -v xvfb-run >/dev/null 2>&1 || ! command -v xdotool >/dev/null 2>&1; then
    echo "SKIP Linux input smoke: xvfb-run/xdotool not installed"
    exit 0
fi

mkdir -p "$OUT"
"$FPC_BIN" -Mobjfpc -Sh "-Fu$ROOT/pascal/iugl" "-Fl$ROOT/bin" \
    "-FE$OUT" "-FU$OUT" "$ROOT/native/iugl/tests/smoke_linux.pas"

xvfb-run -a -s "-screen 0 1280x1024x24 +extension GLX +render -noreset" \
    env SDL_VIDEODRIVER=x11 LIBGL_ALWAYS_SOFTWARE=1 \
        LD_LIBRARY_PATH="$ROOT/bin:$OUT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
        bash -c '
set -euo pipefail
OUT="$1"
"$OUT/smoke_linux" &
pid=$!
cleanup() { kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; }
trap cleanup EXIT
wid=""
for i in $(seq 1 80); do
    if ! kill -0 "$pid" 2>/dev/null; then
        wait "$pid" || { echo "linux input smoke exited early" >&2; exit 1; }
        echo "linux input smoke exited before window appeared" >&2
        exit 1
    fi
    wid="$(xdotool search --onlyvisible --name "iugl linux smoke" 2>/dev/null | head -n 1 || true)"
    if [ -n "$wid" ]; then break; fi
    sleep 0.1
done
if [ -z "$wid" ]; then echo "linux smoke window not found" >&2; exit 1; fi
sleep 0.2

# Focus Edit and type "ab"; then Backspace -> "a", Left, "x" -> "xa",
# End, Delete, "c" -> "xac".
xdotool mousemove --window "$wid" 100 36 click 1
sleep 0.15
xdotool type --delay 80 "ab"
sleep 0.15
xdotool key BackSpace
sleep 0.1
xdotool key Left
sleep 0.1
xdotool type --delay 80 "x"
sleep 0.15
xdotool key End
sleep 0.1
xdotool key Delete
sleep 0.1
xdotool type --delay 80 "c"
sleep 0.15

# Ctrl+A/C, End, Ctrl+V -> "xacxac"; Ctrl+A/Ctrl+X clears, Ctrl+V restores.
xdotool key ctrl+a
sleep 0.1
xdotool key ctrl+c
sleep 0.1
xdotool key End
sleep 0.1
xdotool key ctrl+v
sleep 0.15
xdotool key ctrl+a
sleep 0.1
xdotool key ctrl+x
sleep 0.15
xdotool key ctrl+v
sleep 0.15

# Keyboard selection replaces selected text:
# Home, Shift+End, "1"; Shift+Home, "2"; Shift+Left, "3";
# End, Home, Shift+Right, "5" -> final text "5".
xdotool key Home
sleep 0.1
xdotool key shift+End
sleep 0.1
xdotool type --delay 80 "1"
sleep 0.1
xdotool key shift+Home
sleep 0.1
xdotool type --delay 80 "2"
sleep 0.1
xdotool key shift+Left
sleep 0.1
xdotool type --delay 80 "3"
sleep 0.1
xdotool key End
sleep 0.1
xdotool key Home
sleep 0.1
xdotool key shift+Right
sleep 0.1
xdotool type --delay 80 "5"
sleep 0.15

# Replace with a long known text, click in the middle and insert "Q".
xdotool key ctrl+a
sleep 0.1
xdotool type --delay 60 "abcdefghij0123456789"
sleep 0.2
xdotool mousemove --window "$wid" 100 36 click 1
sleep 0.15
xdotool type --delay 80 "Q"
sleep 0.15

# Drag from before the text to beyond the right edge: selects the whole line.
xdotool mousemove --window "$wid" 21 36
sleep 0.05
xdotool mousedown 1
sleep 0.05
xdotool mousemove --window "$wid" 620 36
sleep 0.1
xdotool mouseup 1
sleep 0.2

# Wheel down over the scrollable panel.
xdotool mousemove --window "$wid" 200 200
sleep 0.1
xdotool click 5
sleep 0.2

# Resize the window; SDL must report 800x600 to the core.
xdotool windowsize "$wid" 800 600
sleep 0.3

# Alt+F4 in windowed mode must produce CLOSE_REQUEST instead of quitting.
xdotool key alt+F4
for i in $(seq 1 60); do
    if ! kill -0 "$pid" 2>/dev/null; then break; fi
    sleep 0.1
done
if kill -0 "$pid" 2>/dev/null; then echo "linux input smoke did not exit" >&2; exit 1; fi
status=0
wait "$pid" || status=$?
if [ "$status" -ne 0 ]; then echo "linux input smoke failed ($status)" >&2; exit "$status"; fi
echo "linux input smoke ok"
' _ "$OUT"
