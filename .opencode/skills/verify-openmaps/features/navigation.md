# Navigation

Starting a planned route opens turn-by-turn guidance: a manoeuvre banner, the route
line, remaining time and distance, speed, and an ongoing trip notification. A user
can advance the trip, pause/resume camera tracking, toggle the overview, change the
mode, and stop guidance (which records the trip).

## Sub-features

- `nav-start` starts guidance from the planned route and shows the banner.
- `nav-simulate` advances the trip and injects positions (`nav.step`, `nav.position`).
- `nav-camera` tracks the position, or fits the whole route (`nav.pause`, `nav.resume`,
  `nav.overview`).
- `nav-mode` re-skins the guidance UI for drive / walk / cycle / transit.
- `nav-notification` reports the ongoing trip notification.
- `nav-stop` ends guidance and records the travelled breadcrumb.

## How to get to it (user POV)

- Tap **Start** on the directions sheet (or the floating Start action).
- While navigating, tap the map icon to toggle the overview and the X to exit.

## Driving it with openmaps_ctl

Preconditions:

- Launched and healthy, with a planned route (`route.plan` after `search.query`).
- `POST_NOTIFICATIONS` granted (`launch.sh` does this) for the ongoing notice.

- **Start.** Run `openmaps_ctl nav.start`. The result has `status: "navigating"`, a
  `mode`, an `instruction`, `totalMeters > 0` and a `position`; the screenshot shows
  the manoeuvre banner, the route line, and the `X`/overview controls.
- **Advance.** Run `openmaps_ctl nav.step --params '{"meters":120,"speed":5}'`.
  `traveledMeters` grows and `distanceToNextManeuver` changes; the stats update.
- **Inject a position.** Run
  `openmaps_ctl nav.position --params '{"lat":52.518,"lon":13.39,"heading":90,"speed":6}'`.
  The tracking camera moves to the sample.
- **Overview.** Run `openmaps_ctl nav.overview`. The result's `overview` flips and the
  camera fits the whole route. Run it again to track.
- **Ongoing notice.** Run `openmaps_ctl nav.notification`. `visible` is `true`, with a
  `title` (the next manoeuvre), a `body` (`… min · … km · Arrives …`), a `progress`, a
  `statusChip` and the `mode`.
- **Re-skin.** Run `openmaps_ctl nav.mode --params '{"mode":"walk"}'`. The result's
  `mode` is `"walk"` and the banner/stats restyle.
- **Stop.** Run `openmaps_ctl nav.stop`. The result is `true`,
  `nav.state.status` is not `navigating`, the banner disappears, and `trips.list`
  gains the finished trip (recording on by default).
- **Proof.** Capture the guidance screen. Run `screenshot.sh navigation`. Keep the
  `nav.start` and `nav.notification` JSON beside it.

## Gotchas

- Guidance needs a planned route on the **controller**; `route.request` alone does
  not set one, so `nav.start` replies `no_route`. Plan with `route.plan` first.
- `nav.stop` records a trip when "Trips to keep" is > 0 (default 20). Clear it with
  `trips.clear` if the proof must not depend on prior trips.
- Without a device fix, `nav.start` still returns `navigating` but the camera has no
  live position until `nav.step`/`nav.position`.
- The in-map `ui.screenshot` composite and `adb screencap` both include the platform
  map; a plain Flutter capture would not.
- The ongoing notice is a foreground-service notification; it lingers in the shade
  until `nav.stop` (or the app is killed).
