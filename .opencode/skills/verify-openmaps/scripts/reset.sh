#!/usr/bin/env bash
# Return OpenMaps to the baseline state every feature recipe assumes.
# Safe to run repeatedly; failures are swallowed so a partially-running app still resets.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${OPENMAPS_CONTROL_PORT:-7981}"

ctl() { python3 "$HERE/openmaps_ctl.py" "$@" --port "$PORT" >/dev/null 2>&1 || true; }

ctl nav.stop
ctl place.clear
ctl route.clear
ctl map.markers.clear
ctl search.recents.clear
ctl map.style.set --params '{"style":"standard"}'
ctl map.traffic --params '{"on":false}'
ctl app.tab --params '{"tab":"explore"}'
ctl map.camera.set --params '{"lat":52.52,"lon":13.405,"zoom":12}'
ctl app.onboarding --params '{"seen":true}'
ctl app.update.dismiss

echo "baseline restored"
