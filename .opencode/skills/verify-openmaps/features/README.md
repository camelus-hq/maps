# OpenMaps verification map

This directory is the maintained source for verifying the user-facing behaviour of
OpenMaps (Camelus Maps). Read this index before driving the app, then use the
matching feature file as the recipe.

## Baseline preconditions

- Launch OpenMaps on `emulator-5554` with the control channel on `127.0.0.1:7981`
  (`scripts/launch.sh`), built with the real backends from `.dart-define.json`.
- Grant `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS` and
  `CAMERA` before the first frame (`launch.sh` does this).
- Run `scripts/doctor.sh` and require `buildMode: "debug"`, `hasMapboxToken: true`
  and a served registry.
- Baseline state: onboarding seen, `style: standard`, `traffic: false`, no selected
  place, no markers, no route, no guidance, camera at `52.52,13.405` zoom 12,
  Explore tab.
- Opening camera: a cold start **locks onto the device** when it can be located
  (permission granted + location services on) — the OS's cached last fix is read at
  bootstrap (no prompt) so the map opens there at zoom 17 with `followingLocation:
  true`, no country flash. When it cannot be located the map opens on **Germany**
  `51.1657,10.4515` zoom 5.6 with `followingLocation: false`. `reset.sh` still
  forces the Berlin `52.52,13.405` zoom-12 baseline for recipes that assume it.
- A deterministic mock fix (`adb emu geo fix 13.4132 52.5219`) so location
  journeys start from a known point.
- Never drive an instance this run did not launch.

## Driving conventions

- Start every recipe from the baseline (`scripts/reset.sh`) unless its preconditions
  say otherwise.
- Commands are literal: `python3 scripts/openmaps_ctl.py <method> --params '<json>'`.
- Prefer stable handles — command ids and place ids — over screen coordinates; use
  `ui.tap` only when the point itself is under test.
- `ui.tap` takes logical pixels (physical ÷ 3 at the 480 dpi emulator).
- Type into a focused field with `adb -s emulator-5554 shell input text`.
- Restore state after a mutation; never delete proof artifacts during cleanup.

## Proof and skip reporting

- Capture the user action and the resulting state, not only the final screen.
- UI proof is a screenshot under `plan/maps/screenshots/verify-openmaps/` showing the
  app identity (the `alpha …` ribbon) plus a command result.
- Mutation proof includes a read-only second view (`map.markers.get`,
  `place.bookmarks`, `map.routeLines`, `trips.list`).
- Record the feature id and the entry point used with every artifact.
- Report an unreachable path with the attempted command and the unmet precondition;
  never report a skipped entry point as verified through a different path.

## Feature entry contract

Each feature file starts with an H1 title and one paragraph of user-visible
behaviour, then exactly four H2 sections in this order:

1. `Sub-features` lists short ids, one line each.
2. `How to get to it (user POV)` lists every user entry point.
3. `Driving it with openmaps_ctl` starts with `Preconditions:` and pairs each user
   action with an exact command and an observable result.
4. `Gotchas` lists traps that can waste or invalidate a run.

## Features

- [Map & map controls](./map.md) — the map home, camera, base style, traffic,
  markers, device location and follow mode.
- [Search & browse](./search.md) — free-text query, recents, category browse and
  category pins.
- [Place details](./place-details.md) — the place sheet, save, OSM details, share,
  nearby and contact actions.
- [Directions](./directions.md) — planning, travel mode, alternatives and endpoint
  editing.
- [Navigation](./navigation.md) — turn-by-turn guidance, progress, overview, the
  ongoing notice and trip recording.
