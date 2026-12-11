---
name: verify-openmaps
description: Drive OpenMaps / Camelus Maps at runtime on an Android emulator - launch the debug build with its JSON-lines control channel, exercise the map, search, place, directions and navigation features the way a user does, and capture screenshots and command output as proof. Use when a change to OpenMaps must be shown working end to end, a runtime bug reproduced, or a feature checked against the real Mapbox/Valhalla/OSM backends.
---

# Verify OpenMaps at runtime

OpenMaps (package `app.camelus.maps`) is a Flutter Android app. Every user-visible
action is a command id served by the debug build's JSON-lines control channel
(AGENTS.md §Driving the app), so a verification run launches **one** instance on an
emulator, drives it over `127.0.0.1:7981`, and captures the real map window plus the
command results. Per-feature recipes live in [`features/`](./features/README.md);
read `features/README.md` before driving anything.

The generated repo-local skill lives at `.opencode/skills/verify-openmaps/`. Helper
paths below are relative to it.

## Launch

Prerequisites: Flutter and Android SDK on `PATH`; an AVD (`flutter emulators`).

1. Start an emulator and wait for boot:

   ```sh
   flutter emulators --launch Pixel_9_Pro      # or Medium_Phone
   adb wait-for-device
   adb shell getprop sys.boot_completed        # wait for "1"
   ```

2. Run the launch helper from the repo root. It builds, installs, launches with the
   control channel, forwards the port, waits for `app.ready`, and restores the
   baseline:

   ```sh
   .opencode/skills/verify-openmaps/scripts/launch.sh          # reuse the APK if present
   .opencode/skills/verify-openmaps/scripts/launch.sh --fresh  # wipe app data first
   ```

   The steps it runs, if you need them individually:

   ```sh
   flutter build apk --debug --flavor direct \
     --dart-define=APP_FLAVOR=direct --dart-define-from-file=.dart-define.json
   adb -s emulator-5554 install -t build/app/outputs/flutter-apk/app-direct-debug.apk
   adb -s emulator-5554 shell am start -S -W -n app.camelus.maps/.MainActivity \
     --es openmaps.control.port 7981
   adb -s emulator-5554 forward tcp:7981 tcp:7981
   ```

   **Ready** means `app.ready` returns `true` **and** `app.state.buildMode` is
   `"debug"`. Android needs the `--es openmaps.control.port` intent extra:
   `MainActivity.getDartEntrypointArgs()` bridges it to Dart's `--control <port>`.
   `-S` (cold start) is required — a plain force-stop races the `singleTop` activity
   and the extra is dropped (see `plan/STATUS.md`).

3. Teardown is `scripts/cleanup.sh` (below). The runtime permissions
   (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS`, `CAMERA`)
   are granted by `launch.sh` before the first frame, so the app does not stall on a
   system dialog.

`.dart-define.json` (gitignored) supplies the real `MAPBOX_TOKEN`, `VALHALLA_URL`,
`CAMELUS_MAP_API_TOKEN` and `NOSTR_NSEC`. Without it the same build is keyless: the
map and routing fall back to in-memory fakes and search uses live OSM. Keep the
defines for realistic screenshots.

## Doctor

One read-only check that answers "is this instance worth driving?" — run it first
whenever anything looks off:

```sh
.opencode/skills/verify-openmaps/scripts/doctor.sh
```

It checks: the device is attached; `app.camelus.maps` is installed; the control
channel answers `app.ready`; the build is `debug` (a release build can never start
the channel); a real Mapbox token is present (`hasMapboxToken: true`, otherwise the
map is a placeholder); and `session.list` serves the registry (>100 command ids).
Exit code is non-zero on any failure. It never mutates state — use
`scripts/reset.sh` to return to baseline.

## Drive

Send one command and print the JSON response:

```sh
python3 .opencode/skills/verify-openmaps/scripts/openmaps_ctl.py app.state
python3 .opencode/skills/verify-openmaps/scripts/openmaps_ctl.py map.camera.set \
  --params '{"lat":52.5219,"lon":13.4132,"zoom":15}'
```

- `openmaps_ctl.py <method> [--params '<json>'] [--port N]` writes one
  `{"id":1,"method":…,"params":…}` line and reads one response; a transport failure
  prints an `error` object and exits 2. The full command list is
  [`docs/control-protocol.md`](../../../docs/control-protocol.md).
- **Synthetic input** is logical pixels: `ui.tap {x,y}`, `ui.swipe {fromX,fromY,toX,toY}`,
  `ui.scroll {x,y,dx,dy}`, `ui.back`. At the default 480 dpi the device is 3× — divide a
  screenshot pixel by 3 to get the logical coordinate.
- **Real typing**: `ui.tap` the field, then `adb -s emulator-5554 shell input text "Query"`.
- **MCP wrapper** (when the agent has MCP): `dart run tool/openmaps_cli/bin/openmaps_cli.dart mcp --connect 127.0.0.1:7981`
  exposes `camelusmaps_execute`, `camelusmaps_list_commands`, `camelusmaps_state`,
  `camelusmaps_screenshot` over the same channel (see `docs/mcp.md`).

## Evidence

Screenshots go to `plan/maps/screenshots/verify-openmaps/` (gitignored via
`plan/.gitignore`; **never commit evidence** — screenshots are observation material):

```sh
.opencode/skills/verify-openmaps/scripts/screenshot.sh map-home          # whole screen
.opencode/skills/verify-openmaps/scripts/screenshot.sh nav --window      # app window only
```

`--window` uses the in-app `ui.screenshot` (native `PixelCopy`) and pulls it with
`adb exec-out run-as app.camelus.maps cat …`; the default uses `adb exec-out screencap
-p`. Both include the Mapbox platform view; a Flutter-only frame grab would not.

Proof standards for this app:

- Exercise the **real user path** — the same command id a tap dispatches — not an
  internal setter. `place.select` is the tap on a pin; `route.plan` is the Directions
  pill; `nav.start` is the Start button.
- Capture the **action and the resulting state**: the command's JSON result, plus a
  screenshot of the changed UI, plus a **second read** of the observable side effect
  (`map.routeLines`, `map.markers.get`, `trips.list`) rather than trusting the first
  reply.
- Verify the **side effect** where one exists: a bookmark must appear in
  `place.bookmarks`; a planned route must appear in `map.routeLines`; a mutation must
  survive a reopen.
- Record the feature id and the entry point used with every artifact.

## Cleanup

```sh
.opencode/skills/verify-openmaps/scripts/cleanup.sh
```

It stops guidance and the selected place, removes the `adb forward`, and force-stops
the app this run cold-started. It **never** deletes `plan/maps/screenshots/verify-openmaps/`.
Run it after every run, passing or failing, so no port or process is stranded.

## Helpers

| Helper | Does |
|---|---|
| `scripts/launch.sh [--fresh]` | build (if needed), install, grant permissions, cold-start with the control channel, forward, wait for ready, reset baseline |
| `scripts/doctor.sh` | read-only health check; non-zero exit when the instance is not worth driving |
| `scripts/reset.sh` | return the app to the baseline state every recipe assumes |
| `scripts/openmaps_ctl.py` | send one control-channel command and print the response |
| `scripts/screenshot.sh <name> [--window]` | capture a PNG into the evidence directory |
| `scripts/cleanup.sh` | stop the instance and remove the forward; evidence is kept |

## Features

The maintained map is [`features/README.md`](./features/README.md):

- [Map & map controls](./features/map.md)
- [Search & browse](./features/search.md)
- [Place details](./features/place-details.md)
- [Directions](./features/directions.md)
- [Navigation](./features/navigation.md)

## Keeping the map honest

As the app changes, use `/maintain-verification-skill` to re-check and extend these
recipes. A new user-facing command with no entry here is a gap in the map.
