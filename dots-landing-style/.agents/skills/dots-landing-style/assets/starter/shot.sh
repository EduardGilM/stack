#!/usr/bin/env bash
# Render one frame of a built scene to PNG with headless Chrome/Chromium.
#   ./shot.sh dist/01-sabana.html out.png [t]
# The page draws a single frame at time t (?t=…) and exposes it as a data URL,
# which avoids the blank WebGL canvas that --screenshot produces in headless mode.
# Override the browser with CHROME=/path/to/chrome.
set -euo pipefail
html="$1"; out="$2"; t="${3:-20}"
browser="${CHROME:-}"
if [ -z "$browser" ]; then
  for b in chromium google-chrome-stable google-chrome chromium-browser; do
    command -v "$b" >/dev/null && { browser="$b"; break; }
  done
fi
[ -n "$browser" ] || { echo "no Chrome/Chromium found (set CHROME=...)" >&2; exit 1; }
timeout 60 "$browser" --headless=new --window-size=1920,960 --dump-dom "file://$(realpath "$html")?t=$t" 2>/dev/null \
  | grep -o 'data-shot="data:image/png;base64,[^"]*' | sed 's/.*base64,//' | base64 -d > "$out"
[ -s "$out" ] || { echo "empty render: check data-err in the page (shader error?)" >&2; exit 1; }
