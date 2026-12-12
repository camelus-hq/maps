# Directions

Directions plans a route from the device's current location to a chosen place and
shows it on the map with travel-mode tabs, time and distance, route alternatives and
mode options. A user opens it from the place sheet's Directions pill or a directions
deep link.

## Sub-features

- `route-plan` plans from the current location to a destination and opens the
  directions sheet.
- `route-mode` switches drive / walk / cycle and re-plans.
- `route-alternatives` lists routes and selects one.
- `route-endpoints` edits the origin, destination and stops, swaps them, or picks on
  the map.
- `route-clear` closes the directions sheet and clears the drawn route.

## How to get to it (user POV)

- Tap **Directions** on a place sheet.
- Open `/directions?destination=<lat>,<lon>` (optionally `&mode=drive|walk|cycle`).
- Tap a route endpoint row to open the place picker.

## Driving it with openmaps_ctl

Preconditions:

- Launched and healthy, with a device fix away from the destination (`launch.sh`
  injects one near Alexanderplatz).
- The destination place is in the current search results; run `search.query` first.

- **Plan a route.** Run `search.query --params '{"text":"Alexanderplatz"}'` then
  `openmaps_ctl route.plan --params '{"id":"way/783052052"}'`. The result is a Route
  with `distanceMeters > 0`, `durationSeconds > 0`, `geometryPoints > 1` and
  `steps`; the screenshot shows the directions sheet with `Your location` →
  `Alexanderplatz`, a green route line, mode tabs and alternatives.
- **Switch the mode.** Run `openmaps_ctl route.mode --params '{"mode":"drive"}'`. The
  result is `"drive"`, the sheet's active tab is Drive, and the time/distance update.
- **Pick an alternative.** Run `openmaps_ctl route.select --params '{"index":1}'`.
  The result is the index and the map highlights that alternative (its chip is
  selected). How many alternatives exist depends on the mode — a cycle plan often
  returns three, a drive plan may return one.
- **Read back what is drawn.** Run `openmaps_ctl map.routeLines`. The result is one
  line per alternative, with a `primary` flag on the selected one and a bounded point
  sample.
- **Swap endpoints.** Run `openmaps_ctl route.swap`. The result is `true` and the
  sheet's two rows swap.
- **Clear.** Run `openmaps_ctl route.clear`. `map.routeLines` becomes `[]` and the
  sheet closes.
- **Proof.** Capture the planning state. Run `screenshot.sh directions`. Keep the
  `route.plan` JSON (distance, duration) and `map.routeLines` beside it.

## Gotchas

- `route.plan` plans **from the device's current location** every time. If the fix is
  at (or very near) the destination the result is a 0 m route or `null` — inject a
  fix, or set a distinct origin with `route.origin {id}`, before asserting a real
  route.
- `route.request {origin,destination,mode}` returns routes **without** touching the
  controller or the UI — it never opens the directions sheet, and `nav.start`
  afterwards reports `no_route`. Use `route.plan` for the user path.
- An unknown destination id returns a `not_found` error that names the id and points
  at `search.query` (no more generic `internal` / "Command failed"); search first.
- The default mode is chosen by trip distance (walk under 2 km, cycle 2–9 km, transit
  9–20 km, drive over 20 km); do not assume `drive`.
- `route.select` indexes the alternative list; an out-of-range index is not a route
  change.
- A transit destination (9–20 km) plans through the MOTIS/Transitous backend instead
  of Valhalla.
