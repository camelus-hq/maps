# Place details

Selecting a place opens a bottom sheet with its name, category, distance, address,
quick actions (Directions, Call, Website), Save and Share, a Write-a-review entry,
and Overview / Reviews / Photos tabs. A user can save it, read its OpenStreetMap
details, copy its address, and browse nearby places.

## Sub-features

- `place-open` opens the place sheet for a selected or known place id.
- `place-region` highlights the extent of an **area** result (a city, region or
  street) and fits the camera to it, instead of dropping a pin at its centre.
- `place-bookmark` saves/removes a place and lists saved places.
- `place-details` returns the merged OpenStreetMap details (contact, hours, access,
  payments, raw tags).
- `place-share` copies a share line (name + OSM link).
- `place-nearby` browses places of the same kind near it.
- `place-actions` hands a phone/e-mail/website to the device.
- `place-clear` dismisses the sheet.

## How to get to it (user POV)

- Tap a search result row, or a pin on the map.
- Open a shared deep link `/place/way/783052052`.

## Driving it with openmaps_ctl

Preconditions:

- Launched and healthy.
- The target place is in the current search results (run `search.query` first) or
  the local store.

- **Open the sheet.** Run `search.query --params '{"text":"Alexanderplatz"}'`, then
  `openmaps_ctl place.select --params '{"id":"way/783052052","focus":false}'`. The
  result is the Place JSON and the screenshot shows the sheet titled
  `Alexanderplatz` with Save, Share, Close, Directions and the
  Overview/Reviews/Photos tabs.
- **Save it.** Run
  `openmaps_ctl place.bookmark --params '{"id":"way/783052052","bookmarked":true}'`.
  The result is `true`, the star fills in the screenshot, and
  `openmaps_ctl place.bookmarks` lists `Alexanderplatz`. Unsave with
  `{"bookmarked":false}`; `place.bookmarks` is `[]`.
- **Highlight a region.** Run `search.query --params '{"text":"Berlin"}'`, then
  `openmaps_ctl place.select --params '{"id":"relation/62422"}'`. The result carries
  `kind: "city"` and `bounds`; the map fits the city and draws its boundary.
  `openmaps_ctl map.area` returns `{areas, holes, lines, bounds}` (non-null) and
  `map.markers.get` is `[]` (an area is not pinned). A point result is the opposite:
  `map.area` is `null` and `map.markers.get` has the one selected pin.
- **Read the details.** Run
  `openmaps_ctl place.details --params '{"id":"way/783052052"}'`. The result carries
  `name`, `category: "square"`, `address: "Berlin, Germany"`, `countryCode: "DE"`
  and `osmTags` (`wikidata`, `name:de`, `wikipedia`, …).
- **Share it.** Run
  `openmaps_ctl place.share --params '{"id":"way/783052052"}'`. The result text is
  `Alexanderplatz\nhttps://www.openstreetmap.org/way/783052052` and it is on the
  clipboard.
- **Copy the address.** Run
  `openmaps_ctl place.copyAddress --params '{"id":"way/783052052"}'`. The result is
  `{id, address}` and `Berlin, Germany` is on the clipboard.
- **Nearby.** Run `openmaps_ctl place.nearby --params '{"id":"way/783052052"}'`. The
  result lists nearby places of the same category and the map shows pins with the
  results sheet.
- **Close.** Run `openmaps_ctl place.clear`. The result is `true` and the screenshot
  shows the sheet gone.
- **Proof.** Capture the open sheet and the saved list. Run
  `screenshot.sh place-sheet`; keep the `place.bookmarks` JSON beside it.

## Gotchas

- `place.select` needs the id in the current search results or the local store; an
  unknown id returns `{"code":"not_found","message":"Place not found: …"}` (not a
  generic `internal`), naming the id and pointing at `search.query`.
- Call/Website are greyed out for a place with no phone/site (Alexanderplatz has
  none) — that is correct, not a failure.
- An area highlight follows the **OSM element** the result points at: a city comes
  back as its whole boundary relation (the reason it can take a moment). A street is
  one OSM way of many, so every same-named way within ~2.5 km is fetched and the run
  connected to the result is drawn as one line (a disconnected street that merely
  shares the name is dropped).
- `place.nearby` clears the selected place and switches to the category sheet, so
  the place sheet closes.
- `place.share` and `place.copyAddress` write the clipboard; `adb shell cmd clipboard`
  is not available on every image, so assert the returned text, not a paste.
- Saving a place persists in the local database; unsave it (or launch `--fresh`) so
  the next run starts clean.
