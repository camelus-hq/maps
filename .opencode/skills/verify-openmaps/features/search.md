# Search & browse

Search finds places by free text or by browsing a category, returns live results
with distance and category, and records recent searches. A user reaches it from the
search bar, types a query, and either opens a result or clears back to Recents.

## Sub-features

- `search-query` runs a free-text query and lists results with name, category,
  address and distance.
- `search-open` opens a result in the place sheet (see place-details).
- `search-recents` records recent searches and lets the user clear them.
- `search-categories` lists the browse categories grouped for the picker and marks
  the pinned ones.
- `search-category` browses one category near the map with pins and a results sheet.
- `search-pin` pins/unpins a category chip under the search bar (up to 10).

## How to get to it (user POV)

- Tap the **Search here** bar on the map home; the full-screen search view opens with
  the keyboard.
- Type a query; results replace the Recents list as the provider answers.
- The **Recent** section lists past searches; **Clear recents** empties it.
- The category chips under the search bar (Parks, Cafes, Water fountain, …) browse a
  category on the map.

## Driving it with openmaps_ctl

Preconditions:

- Launched and healthy.
- Baseline restored; the query `Alexanderplatz` returns results.

- **Open search like a user.** Tap the search bar. Run
  `openmaps_ctl ui.tap --params '{"x":150,"y":60}'`. The search view opens with an
  empty **Search here** field; `search.recents` is `[]` on a fresh run.
- **Type a query.** Run
  `adb -s emulator-5554 shell input text "Alexanderplatz"`. Within a few seconds the
  result list shows `Alexanderplatz` as a `square`, a `pedestrian`, several `stop`s
  and a `subway_entrance`, each with a distance.
- **Query through the command.** Run
  `openmaps_ctl search.query --params '{"text":"Brandenburg Gate"}'`. The result is a
  list of places whose first entry is `Brandenburg Gate` with an id
  (`way/518071791`).
- **Open a result.** With results present, run
  `openmaps_ctl place.select --params '{"id":"way/783052052","focus":false}'`. The
  place sheet opens on the map (see place-details).
- **Recents.** Run `openmaps_ctl search.recents`. Opening a place adds it (newest
  first). Run `openmaps_ctl search.recents.clear`; the result is `true` and
  `search.recents` is `[]`.
- **Categories.** Run `openmaps_ctl search.categories`; the result groups the
  categories and marks the pinned ones. Run
  `openmaps_ctl search.category --params '{"name":"Cafes"}'`; the result lists nearby
  cafes (e.g. `Starbucks`, `cafe`, with an address and OSM tags).
- **Proof.** Capture the populated result list. Run `screenshot.sh search-results`.
  The PNG shows the typed query and the result rows; keep it with the `search.query`
  JSON.

## Gotchas

- A place id is only resolvable while it is in the current search results or in the
  local store. Selecting or planning to an id the app does not know throws
  `NotFoundException`, which the channel reports as the generic `internal` /
  "Command failed" — search first, then act.
- Results need a live provider; the default `camelus` backend talks to
  `photon.map.camelus.app`. Without a network the list stays empty and Recents is the
  only working state.
- `ui.tap` on the search bar must use logical pixels: the bar sits at logical
  ≈ `(150, 60)` on the 480 dpi emulator.
- `search.query` updates the search state but does not by itself push the full-screen
  search view; pair it with the map pins, or open the view with a tap when the
  *screen* is the proof.
- The category picker's pinned set persists in settings; `reset.sh` does not unpin,
  so a recipe that asserts the exact pinned list should pin/unpin explicitly.
