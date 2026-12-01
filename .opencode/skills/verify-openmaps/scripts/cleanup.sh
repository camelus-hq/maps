#!/usr/bin/env bash
# Tear down the OpenMaps instance this run launched. Evidence is never touched.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERIAL="${OPENMAPS_SERIAL:-emulator-5554}"
PORT="${OPENMAPS_CONTROL_PORT:-7981}"
PKG=app.camelus.maps

python3 "$HERE/openmaps_ctl.py" nav.stop --port "$PORT" >/dev/null 2>&1 || true
python3 "$HERE/openmaps_ctl.py" place.clear --port "$PORT" >/dev/null 2>&1 || true
adb -s "$SERIAL" forward --remove "tcp:$PORT" >/dev/null 2>&1 || true
# Stop the package this run cold-started; it is a single app instance, not a shared service.
adb -s "$SERIAL" shell am force-stop "$PKG" >/dev/null 2>&1 || true

echo "cleaned up $PKG on $SERIAL (evidence kept)"
