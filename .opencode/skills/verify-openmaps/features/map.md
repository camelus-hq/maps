# Map & map controls

The map home is where the app opens: a live Mapbox map with the search bar, a row
of category chips, the layers and my-location buttons, and the Explore / You /
Contribute bottom nav. A user pans and zooms the map, switches the base style,
toggles traffic, drops custom markers, and follows the device location.

## Sub-features

- `map-view` shows the tile map at the current camera; a cold start locks on the
  device location when it can be located (else it opens on Germany
  `51.1657,10.4515` zoom 5.6), and the `reset.sh` baseline is Berlin `52.52,13.405`
  at zoom 12.
- `map-camera` sets the camera lat/lon/zoom/bearing/tilt and reads it back.
- `map-style` switches the base style between standard and satellite (and terrain).
- `map-traffic` toggles the traffic overlay.
- `map-markers` replaces, lists and clears custom map markers.
- `map-location` reports the device fix (`hasFix`, `lost`) and centres on it.
- `map-follow` follows the device location and picks north-up vs heading-up while
  following.
- `map-tabs` switches the bottom-nav tab between Explore, You and Contribute.

## How to get to it (user POV)

- Launching the app lands on the map home (`/`) once onboarding is past.
- The search bar, the category chips, the layers button and the my-location button
  sit on the map.
- The bottom nav selects Explore, You or Contribute.
- A deep link `/?at=<lat>,<lon>,<zoom>z` snaps the camera, the same URL a shared
  link carries.

## Driving it with openmaps_ctl

Preconditions:

- Launched and healthy (`scripts/doctor.sh` passes).
- Baseline restored (`scripts/reset.sh`).

- **Read the home state.** Run `openmaps_ctl app.state`. `buildMode` is `"debug"`,
  `style` is `"standard"`, `traffic` is `false`, and `camera` is near
  `52.52,13.405`.
- **Move the camera.** Run
  `openmaps_ctl map.camera.set --params '{"lat":52.5219,"lon":13.4132,"zoom":15}'`.
  The result echoes the new camera and the screenshot shows Alexanderplatz centred.
- **Switch the base style.** Run
  `openmaps_ctl map.style.set --params '{"style":"satellite"}'`. The result is
  `"satellite"`, `map.style.get` agrees, and the screenshot shows satellite imagery.
- **Toggle traffic.** Run `openmaps_ctl map.traffic --params '{"on":true}'`. The
  result is `true` and the roads redraw with traffic colouring. Run it with
  `{"on":false}` to clear.
- **Drop and clear a marker.** Run
  `openmaps_ctl map.markers.set --params '{"markers":[{"id":"probe","lat":52.52,"lon":13.405}]}'`.
  The result is `{"count":1}` and `map.markers.get` lists `probe`. Run
  `openmaps_ctl map.markers.clear`; the result is `{"count":0}` and
  `map.markers.get` is `[]`.
- **Location.** Run `openmaps_ctl map.location`. With the mock fix, `hasFix` is
  `true` and `lost` is `false`, and `lat`/`lon` are near the injected fix. Run
  `openmaps_ctl map.myLocation`; the camera jumps to the fix at a high zoom.
- **Follow.** Run `openmaps_ctl map.followMyLocation`; the result is the new follow
  state. Run `openmaps_ctl map.orientation`; the result is `north` or `heading`.
- **Tabs.** Run `openmaps_ctl app.tab --params '{"tab":"you"}'`. The result is
  `"you"` and the screenshot shows the You tab.
- **Proof.** Capture the changed map. Run `screenshot.sh map-controls`. The PNG
  shows the app identity ribbon and the chosen style/camera; keep it in
  `plan/maps/screenshots/verify-openmaps/`.

## Gotchas

- `flutter run --control 7981` is not a real Flutter flag — `docs/control-protocol.md`
  and `docs/mcp.md` still show it. On Android the control port is the
  `openmaps.control.port` intent extra (see `launch.sh`).
- The map is a platform view. A Flutter-only frame grab is blank where the map is;
  use `adb exec-out screencap` or `screenshot.sh --window` (`ui.screenshot`
  composites it natively).
- A clean launch shows an **Update available** prompt because the dev manifest
  advertises a newer build than the local one. Dismiss it with
  `openmaps_ctl app.update.dismiss`; never tap Update (it downloads and installs an
  APK).
- First run from an empty data dir shows a location permission dialog; `launch.sh`
  grants it via `adb`, but if you skip that the map stays fixed on the default
  camera.
- Onboarding gates the map ("Welcome to Camelus Maps" → Accept & continue).
  `openmaps_ctl app.onboarding --params '{"seen":true}'` clears it (`reset.sh` does
  this).
- `ui.tap` coordinates are logical pixels at 3× density: a screenshot point maps to
  logical `(x/3, y/3)`.
- `map.style.set` accepts `terrain` but only standard and satellite are verified
  against this token; the base style is our own Mapbox style, not Google's.
- The `alpha …` ribbon top-right is the app's alpha banner and the green outline is
  its alpha border — part of the app, not a rendering fault.
- Debug builds resolve the live-share and review relays to `AppConfig.debugRelays`
  (`ws://192.168.0.21:10547`, unreachable here); the signed-in account's NIP-65
  relays are still real, so do not publish from a verification run.
