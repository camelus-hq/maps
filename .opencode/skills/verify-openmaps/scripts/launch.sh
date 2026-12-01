#!/usr/bin/env bash
# Launch OpenMaps on an Android emulator with the JSON control channel, ready to drive.
#
#   scripts/launch.sh            # reuse an installed build (build the APK if missing)
#   scripts/launch.sh --fresh    # wipe app data first (empty data dir: migrations + onboarding)
#
# Env: OPENMAPS_SERIAL (default emulator-5554), OPENMAPS_CONTROL_PORT (default 7981)
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(git -C "$HERE" rev-parse --show-toplevel)"
cd "$REPO_ROOT"

SERIAL="${OPENMAPS_SERIAL:-emulator-5554}"
PORT="${OPENMAPS_CONTROL_PORT:-7981}"
PKG=app.camelus.maps
APK=build/app/outputs/flutter-apk/app-direct-debug.apk
ADB=(adb -s "$SERIAL")
FRESH=0
[[ "${1:-}" == "--fresh" ]] && FRESH=1

echo "==> waiting for $SERIAL"
"${ADB[@]}" wait-for-device
until [[ "$("${ADB[@]}" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]]; do
  sleep 2
done

if [[ ! -f "$APK" ]]; then
  echo "==> building the debug APK (real backends from .dart-define.json)"
  flutter build apk --debug --flavor direct \
    --dart-define=APP_FLAVOR=direct --dart-define-from-file=.dart-define.json
fi

echo "==> installing $APK"
# A leftover install with a higher version code blocks the update; drop it first.
"${ADB[@]}" uninstall "$PKG" >/dev/null 2>&1 || true
"${ADB[@]}" install -t "$APK" >/dev/null

if [[ $FRESH == 1 ]]; then
  echo "==> clearing app data"
  "${ADB[@]}" shell pm clear "$PKG" >/dev/null
fi

# Grant the runtime permissions before the first frame, so journeys do not stall
# on a system dialog.
"${ADB[@]}" shell pm grant "$PKG" android.permission.ACCESS_FINE_LOCATION 2>/dev/null || true
"${ADB[@]}" shell pm grant "$PKG" android.permission.ACCESS_COARSE_LOCATION 2>/dev/null || true
"${ADB[@]}" shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS 2>/dev/null || true
"${ADB[@]}" shell pm grant "$PKG" android.permission.CAMERA 2>/dev/null || true

echo "==> launching with the control channel on port $PORT"
# -S cold-starts: a plain force-stop races the singleTop activity and the control
# extra is dropped (plan/STATUS.md).
"${ADB[@]}" shell am start -S -W -n "$PKG/.MainActivity" \
  --es openmaps.control.port "$PORT" >/dev/null
"${ADB[@]}" forward "tcp:$PORT" "tcp:$PORT" >/dev/null

echo "==> waiting for app.ready"
for _ in $(seq 1 60); do
  if python3 "$HERE/openmaps_ctl.py" app.ready --port "$PORT" 2>/dev/null | grep -q '"result": true'; then
    break
  fi
  sleep 2
done

# A deterministic fix near Alexanderplatz so location-dependent journeys start
# from a known point.
"${ADB[@]}" emu geo fix 13.4132 52.5219 >/dev/null 2>&1 || true

bash "$HERE/reset.sh"
echo "OK: OpenMaps ready on $SERIAL; control channel 127.0.0.1:$PORT"
