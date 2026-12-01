#!/usr/bin/env bash
# Read-only health check: is this OpenMaps instance worth driving?
# Non-zero exit on any failure. Never mutates state.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERIAL="${OPENMAPS_SERIAL:-emulator-5554}"
PORT="${OPENMAPS_CONTROL_PORT:-7981}"
PKG=app.camelus.maps
fail=0

pass() { echo "PASS $1"; }
bad() { echo "FAIL $1: $2"; fail=1; }

if adb -s "$SERIAL" get-state 2>/dev/null | grep -q device; then
  pass "device $SERIAL attached"
else
  bad "device" "$SERIAL not attached (adb devices)"
fi

VERSION="$(adb -s "$SERIAL" shell dumpsys package "$PKG" 2>/dev/null | grep -m1 versionName | tr -d '\r')"
if [[ -n "$VERSION" ]]; then
  pass "installed $PKG ($VERSION)"
else
  bad "install" "$PKG is not installed"
fi

READY="$(python3 "$HERE/openmaps_ctl.py" app.ready --port "$PORT" 2>/dev/null)"
if [[ "$READY" == *'"result": true'* ]]; then
  pass "control channel 127.0.0.1:$PORT answers app.ready"
else
  bad "control channel" "no app.ready from :$PORT ($READY)"
fi

STATE="$(python3 "$HERE/openmaps_ctl.py" app.state --port "$PORT" 2>/dev/null)"
if [[ "$STATE" == *'"buildMode": "debug"'* ]]; then
  pass "debug build (the channel cannot start in release)"
else
  bad "build mode" "expected debug: $STATE"
fi
if [[ "$STATE" == *'"hasMapboxToken": true'* ]]; then
  pass "real Mapbox token wired"
else
  bad "map token" "no MAPBOX_TOKEN: the map is a fake placeholder"
fi

COUNT="$(python3 "$HERE/openmaps_ctl.py" session.list --port "$PORT" 2>/dev/null | grep -c '"id"')"
if [[ "${COUNT:-0}" -gt 100 ]]; then
  pass "command registry served ($COUNT ids)"
else
  bad "registry" "expected >100 command ids, got ${COUNT:-0}"
fi

exit "$fail"
