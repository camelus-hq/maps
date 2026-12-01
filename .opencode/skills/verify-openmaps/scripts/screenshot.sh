#!/usr/bin/env bash
# Capture a screenshot into the evidence directory (gitignored; never committed).
#
#   scripts/screenshot.sh map-home            # whole screen, including the map
#   scripts/screenshot.sh nav --window        # app window only, Mapbox composited
#
# Env: OPENMAPS_SERIAL, OPENMAPS_CONTROL_PORT, OPENMAPS_EVIDENCE_DIR
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(git -C "$HERE" rev-parse --show-toplevel)"
SERIAL="${OPENMAPS_SERIAL:-emulator-5554}"
PORT="${OPENMAPS_CONTROL_PORT:-7981}"
PKG=app.camelus.maps
NAME="${1:?usage: screenshot.sh <name> [--window]}"
DIR="${OPENMAPS_EVIDENCE_DIR:-$REPO_ROOT/plan/maps/screenshots/verify-openmaps}"
mkdir -p "$DIR"
OUT="$DIR/$NAME.png"

if [[ "${2:-}" == "--window" ]]; then
  # PixelCopy of the app window (no status bar); the pull needs a debuggable build.
  DEVICE_PATH="/data/data/$PKG/cache/$NAME.png"
  python3 "$HERE/openmaps_ctl.py" ui.screenshot \
    --params "{\"path\":\"$DEVICE_PATH\"}" --port "$PORT" >/dev/null
  adb -s "$SERIAL" exec-out run-as "$PKG" cat "$DEVICE_PATH" > "$OUT"
else
  adb -s "$SERIAL" exec-out screencap -p > "$OUT"
fi

echo "$OUT"
