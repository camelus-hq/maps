import 'dart:async';
import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/result.dart';
import '../domain/entities/camera.dart';
import '../domain/entities/lat_lon.dart';
import '../domain/entities/lat_lon_bounds.dart';
import '../domain/entities/marker.dart';
import '../domain/entities/place.dart';
import '../domain/entities/place_category.dart';
import '../domain/ports/map_service.dart';
import 'follow.dart';
import 'home.dart';
import 'location.dart';
import 'map_camera.dart';
import 'map_viewport.dart';
import 'place.dart';
import 'ports.dart';
import 'saved_places.dart';
import 'usecases.dart';

/// The explicit lifecycle of a search.
///
/// One [SearchPhase] replaces the old `status` + `onMap` pair, so every UI
/// consumer switches on a single phase instead of inferring the state from
/// several flags that could drift apart. That drift was a real bug: a finished
/// plain search kept its results (and the camera they were fitted to) after one
/// was opened, so replaying the camera onto the chosen place looked like the
/// user had panned away and re-summoned the "Search this area" affordance.
enum SearchPhase {
  /// Nothing searched: the recent list (and no result pins).
  idle,

  /// A query is running (a debounce is pending or the provider is in flight).
  loading,

  /// A plain text search's list, shown on the search screen. Picking a result
  /// ends the search and hands the map to the place details.
  results,

  /// A result set pinned on the map as a selectable set — a category browse or
  /// the search screen's "Show on map". Picking a place keeps the set.
  browse,

  /// The last query failed; [SearchState.error] carries the reason.
  error,
}

/// Immutable search state surfaced to the search UI.
class SearchState {
  const SearchState({
    this.query = '',
    this.phase = SearchPhase.idle,
    this.results = const <Place>[],
    this.error,
    this.lastQuery,
    this.resultsCamera,
    this.showSkeleton = false,
  });

  final String query;
  final SearchPhase phase;
  final List<Place> results;
  final AppException? error;

  /// The query the current results came from (null when there are none).
  final String? lastQuery;

  /// The camera the results were fitted to; used to detect a later pan.
  final Camera? resultsCamera;

  final bool showSkeleton;

  SearchState copyWith({
    String? query,
    SearchPhase? phase,
    List<Place>? results,
    AppException? error,
    bool clearError = false,
    String? lastQuery,
    bool clearResults = false,
    Camera? resultsCamera,
    bool? showSkeleton,
  }) => SearchState(
    query: query ?? this.query,
    phase: phase ?? this.phase,
    results: clearResults ? const <Place>[] : (results ?? this.results),
    error: clearError ? null : (error ?? this.error),
    lastQuery: clearResults ? null : (lastQuery ?? this.lastQuery),
    resultsCamera: clearResults ? null : (resultsCamera ?? this.resultsCamera),
    showSkeleton: showSkeleton ?? this.showSkeleton,
  );
}

/// Drives search-as-you-type (debounced) and records recent queries.
///
/// Stale responses are dropped: a result is applied only if the query still
/// matches the latest input.
class SearchController extends Notifier<SearchState> {
  static const Duration _debounceDelay = Duration(milliseconds: 300);

  Timer? _debounce;
  Timer? _skeleton;

  @override
  SearchState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _skeleton?.cancel();
    });
    return const SearchState();
  }

  void _beginLoading({required String query, bool clearResults = false}) {
    _skeleton?.cancel();
    state = state.copyWith(
      query: query,
      phase: SearchPhase.loading,
      clearResults: clearResults,
      clearError: true,
      showSkeleton: clearResults || state.results.isEmpty,
    );
  }

  void _awaitSkeleton() {
    if (state.phase != SearchPhase.loading || state.showSkeleton) {
      return;
    }
    _skeleton?.cancel();
    _skeleton = Timer(_debounceDelay, () {
      if (state.phase == SearchPhase.loading) {
        state = state.copyWith(showSkeleton: true);
      }
    });
  }

  void queryChanged(String query) {
    _debounce?.cancel();
    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      _skeleton?.cancel();
      state = state.copyWith(
        query: query,
        phase: SearchPhase.idle,
        clearResults: true,
        clearError: true,
        showSkeleton: false,
      );
      return;
    }
    _beginLoading(query: query);
    _debounce = Timer(
      _debounceDelay,
      () => unawaited(_run(trimmed, expectedQuery: trimmed)),
    );
  }

  /// Submits [query]. A query that names a browse category ("cafes", "coffee")
  /// browses it near the map view and returns to the map, where the results
  /// sheet shows the places pinned.
  ///
  /// [category], when given, is the category the caller already resolved for the
  /// query — the UI matches the *localized* category names (German "Cafés") the
  /// domain cannot know, and hands the match over so the browse runs without a
  /// second, English-only lookup.
  Future<void> submit(String query, {PlaceCategory? category}) async {
    _debounce?.cancel();
    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await ref.read(recentSearchesProvider.notifier).recordQuery(trimmed);
    _beginLoading(query: query);
    // A query that *names* a browse category ("cafes", "coffee", "water
    // fountain") browses the category where the *user* is, so every matching
    // place in the area is listed rather than only the name matches. The map
    // stays visible behind the results sheet; the search screen pops back to it.
    final PlaceCategory? resolved = category ?? placeCategoryForSearch(trimmed);
    if (resolved != null) {
      ref.read(selectedCategoryProvider.notifier).select(resolved.label);
      await _browse(resolved, displayQuery: resolved.label, useViewport: false);
      return;
    }
    await _run(trimmed, expectedQuery: trimmed);
  }

  /// A plain text search that never diverts to a category browse.
  ///
  /// Used when the search screen is picking a place for a saved Home/Work slot:
  /// a query that happens to name a category ("cafes") should still list the
  /// places it matches there, not open the category results.
  Future<void> submitText(String query) async {
    _debounce?.cancel();
    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await ref.read(recentSearchesProvider.notifier).recordQuery(trimmed);
    _beginLoading(query: query);
    await _run(trimmed, expectedQuery: trimmed);
  }

  /// Pins the current results on the map as a persistent, selectable set (the
  /// search screen's "Show on map" action).
  ///
  /// No-op unless there is a finished result set to show. It does not re-run
  /// the query or move the camera — the results are already the ones on screen.
  void showOnMap() {
    if (state.phase != SearchPhase.results || state.results.isEmpty) {
      return;
    }
    state = state.copyWith(phase: SearchPhase.browse);
  }

  /// Browses a category around the user (the chips / `search.category`
  /// command). Uses the POI category index near the user's location, bounded to
  /// the visible map (capped to ~1 km), falling back to a proximity-biased,
  /// equally bounded text search. Does not record a recent search.
  ///
  /// The map stays visible: selecting a category shows the `CategoryResultsSheet`
  /// over the highlighted pins, so it also publishes the category to
  /// [selectedCategoryProvider].
  Future<void> browseCategory(PlaceCategory category) async {
    ref.read(selectedCategoryProvider.notifier).select(category.label);
    // The map is on screen, so browse what the user is actually looking at.
    await _browse(category, displayQuery: category.label, useViewport: true);
  }

  Future<void> _browse(
    PlaceCategory category, {
    required String displayQuery,
    bool useViewport = true,
  }) async {
    _debounce?.cancel();
    _beginLoading(query: displayQuery, clearResults: true);
    final LatLon? location = await _currentProximity();
    final LatLonBounds? viewport = _viewportBounds();
    // Where to centre the browse: the user's location when we have a fix, else
    // the map viewport (and, browsing from the search screen, the viewport is
    // ignored because a previous text search can have fitted it somewhere
    // unrelated). There is no text-search substitute: a category the provider
    // cannot browse is shown as an error.
    final bool useViewportBounds = useViewport || location == null;
    final LatLonBounds? bounds = useViewportBounds ? viewport : null;
    final LatLon? center = location ?? viewport?.center;
    if (center == null) {
      _fail(
        const ValidationException('Turn on location to browse nearby places.'),
      );
      return;
    }
    final Result<List<Place>> result = await ref.read(browseCategoryProvider)(
      category.id,
      proximity: center,
      bounds: bounds,
    );
    if (displayQuery != state.query.trim()) {
      return;
    }
    result.fold(
      ok: (List<Place> places) => _applyResults(
        places,
        expectedQuery: displayQuery,
        // Keep the map where the user is looking and ease out only as far as
        // the found pins need; a browse is not a jump to the results' centre.
        keepCenter: true,
        // A browse is a persistent pin set the user picks from.
        onMap: true,
      ),
      err: _fail,
    );
  }

  /// Surfaces a failed browse as an error state — never a silent substitute —
  /// and drops the previous category's pins so stale places do not linger.
  void _fail(AppException error) {
    _showError(error);
    unawaited(ref.read(mapServiceProvider).setMarkers(const <Marker>[]));
  }

  void _showError(AppException error) {
    _skeleton?.cancel();
    state = state.copyWith(
      phase: SearchPhase.error,
      clearResults: true,
      error: error,
      showSkeleton: false,
    );
  }

  Future<void> _run(
    String text, {
    required String expectedQuery,
    LatLonBounds? bounds,
  }) async {
    _awaitSkeleton();
    final LatLon? proximity = await _currentProximity();
    final Result<List<Place>> result = await ref.read(searchPlacesProvider)(
      text,
      proximity: proximity,
      bounds: bounds,
    );
    if (expectedQuery != state.query.trim()) {
      return;
    }
    result.fold(
      ok: (List<Place> places) =>
          _applyResults(places, expectedQuery: expectedQuery),
      err: _showError,
    );
  }

  void _applyResults(
    List<Place> places, {
    required String expectedQuery,
    bool keepCenter = false,
    bool onMap = false,
  }) {
    _skeleton?.cancel();
    final MapService map = ref.read(mapServiceProvider);
    ref.read(followModeProvider.notifier).disable();
    state = state.copyWith(
      phase: onMap ? SearchPhase.browse : SearchPhase.results,
      results: places,
      lastQuery: expectedQuery,
      clearError: true,
      showSkeleton: false,
    );
    unawaited(
      map.setMarkers(<Marker>[
        for (final Place place in places)
          Marker(id: place.id, position: place.position),
      ]),
    );
    if (places.isEmpty) {
      return;
    }
    final List<LatLon> points = <LatLon>[
      for (final Place place in places) place.position,
    ];
    final Future<void> move;
    if (keepCenter) {
      // Keep the current target; zoom out (animated) until the pins are in
      // view. Without a measured viewport we cannot compute a zoom, so fall
      // back to a plain fit.
      final Size? viewport = ref.read(mapViewportProvider);
      move = viewport == null
          ? map.fitCoordinates(points, animated: true)
          : map.moveCamera(
              map.camera.including(
                points,
                widthPx: viewport.width,
                heightPx: viewport.height,
              ),
              animated: true,
            );
    } else {
      move = map.fitCoordinates(points);
    }
    unawaited(
      move.then((_) {
        if (state.lastQuery == expectedQuery) {
          state = state.copyWith(resultsCamera: map.camera);
        }
      }),
    );
  }

  /// The user's current position, used to bias results toward them.
  ///
  /// Read live from the shared [userLocationProvider] on every query — never
  /// latched to the first fix of the session. This is the explicit fix for a
  /// search running after the user has moved: its proximity is wherever the
  /// user is *now*, not where they were when search was first opened.
  ///
  /// Falls back to the OS's last known fix only for the brief window before the
  /// [LocationTracker] has seeded itself (a fix normally arrives at once).
  Future<LatLon?> _currentProximity() async {
    final LatLon? tracked = ref.read(userLocationProvider);
    if (tracked != null) {
      return tracked;
    }
    try {
      return (await ref.read(locationServiceProvider).lastKnown())?.position;
    } catch (_) {
      return null;
    }
  }

  /// The map viewport as a geographic rectangle, or `null` before the map has
  /// been laid out. A category ("near me") browse keeps its POI query inside
  /// this rectangle so it only ever returns places the user can actually see.
  LatLonBounds? _viewportBounds() {
    final Size? viewport = ref.read(mapViewportProvider);
    if (viewport == null) {
      return null;
    }
    return LatLonBounds.fromCamera(
      ref.read(mapServiceProvider).camera,
      widthPx: viewport.width,
      heightPx: viewport.height,
    );
  }

  /// Browses places around an arbitrary [center] (the place sheet's "Nearby"
  /// action). Uses the canonical category when known, else a text search of the
  /// category label. Like [browseCategory] it does not record a recent search.
  Future<void> browseNear(
    LatLon center, {
    required String label,
    PlaceCategory? category,
    String? text,
  }) async {
    _debounce?.cancel();
    _beginLoading(query: label, clearResults: true);
    Result<List<Place>> result;
    if (category != null) {
      result = await ref.read(browseCategoryProvider)(
        category.id,
        proximity: center,
      );
    } else {
      result = await ref.read(searchPlacesProvider)(
        (text ?? label).trim(),
        proximity: center,
      );
    }
    if (label != state.query.trim()) {
      return;
    }
    result.fold(
      ok: (List<Place> places) =>
          _applyResults(places, expectedQuery: label, onMap: true),
      err: _showError,
    );
  }

  /// Ends a finished plain search whose result the user has opened.
  ///
  /// A plain list has no on-map surface to return to, so the place details take
  /// over and the results (with the camera they were fitted to) must not linger
  /// — otherwise replaying the camera onto the chosen place looked like the user
  /// had panned away from a still-active result set.
  ///
  /// Unlike [reset] this leaves the map markers alone: the caller owns the pins
  /// ([`place.select`] is about to replace them with the single chosen pin).
  void endSearch() {
    _debounce?.cancel();
    _skeleton?.cancel();
    if (state.phase == SearchPhase.idle) {
      return;
    }
    state = const SearchState();
  }

  void reset() {
    _debounce?.cancel();
    _skeleton?.cancel();
    state = const SearchState();
    // The result pins are drawn by the map, not the state tree, so clearing the
    // state alone would leave them on the map (deselecting a category chip or
    // closing the sheet left the POIs behind). Drop them with the results.
    //
    // Skipped when nothing is drawn: the search screen resets on open, and a
    // native `deleteAll()` round-trip on its very first frame (which also runs
    // during the push transition) is pure overhead.
    final MapService map = ref.read(mapServiceProvider);
    if (map.markers.isNotEmpty) {
      unawaited(map.setMarkers(const <Marker>[]));
    }
  }
}

final NotifierProvider<SearchController, SearchState> searchControllerProvider =
    NotifierProvider<SearchController, SearchState>(SearchController.new);

/// True when an on-map result set is shown but the map has been panned away
/// from it — the "Search this area" affordance.
///
/// It belongs to the [SearchPhase.browse] surface only: a plain search list
/// lives on the search screen, and once a place is open the place details own
/// the map, so neither shows the affordance.
final Provider<bool> searchAreaVisibleProvider = Provider<bool>((Ref ref) {
  final SearchState search = ref.watch(searchControllerProvider);
  final Place? selected = ref.watch(selectedPlaceProvider);
  final Camera? camera = ref.watch(mapCameraProvider).value;
  final Camera? fitted = search.resultsCamera;
  if (search.phase != SearchPhase.browse ||
      selected != null ||
      fitted == null ||
      camera == null ||
      search.results.isEmpty) {
    return false;
  }
  return camera.target.distanceTo(fitted.target) > 500;
});
