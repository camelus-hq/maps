import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/result.dart';
import '../domain/entities/camera.dart';
import '../domain/entities/cycling_options.dart';
import '../domain/entities/lat_lon.dart';
import '../domain/entities/location_sample.dart';
import '../domain/entities/place.dart';
import '../domain/entities/route.dart';
import '../domain/entities/route_line.dart';
import '../domain/entities/transit.dart';
import '../domain/entities/transit_stop_marker.dart';
import '../domain/entities/travel_mode.dart';
import '../domain/entities/walking_options.dart';
import '../domain/ports/map_service.dart';
import 'follow.dart';
import 'location.dart';
import 'ports.dart';
import 'saved_places.dart';
import 'usecases.dart';

enum RouteStatus { idle, loading, data, error }

/// The kind of endpoint a directions field maps to.
enum RouteEndpointField { origin, destination, stop }

/// A directions endpoint: the start, the destination, or an intermediate stop.
///
/// [stopIndex] is the index of an existing stop to edit; a `null` index on a
/// [RouteEndpointField.stop] target means "a new stop to be appended".
class RouteEndpointTarget {
  const RouteEndpointTarget(this.field, {this.stopIndex});

  const RouteEndpointTarget.origin()
    : field = RouteEndpointField.origin,
      stopIndex = null;

  const RouteEndpointTarget.destination()
    : field = RouteEndpointField.destination,
      stopIndex = null;

  const RouteEndpointTarget.stop([this.stopIndex])
    : field = RouteEndpointField.stop;

  final RouteEndpointField field;
  final int? stopIndex;

  /// Whether this target edits the stop at [index].
  bool get isExistingStop =>
      field == RouteEndpointField.stop && stopIndex != null && stopIndex! >= 0;

  @override
  bool operator ==(Object other) =>
      other is RouteEndpointTarget &&
      other.field == field &&
      other.stopIndex == stopIndex;

  @override
  int get hashCode => Object.hash(field, stopIndex);

  @override
  String toString() => field == RouteEndpointField.stop
      ? 'stop@${stopIndex ?? 'new'}'
      : field.name;
}

/// The default maximum bike access/egress leg (minutes). Matches MOTIS's own
/// 15-minute default for `maxPreTransitTime` / `maxPostTransitTime`, so the
/// default selection sends nothing and lets the provider decide.
const int defaultTransitBikeMinutes = 15;

/// Immutable directions state for the route-preview sheet.
class RouteState {
  const RouteState({
    this.status = RouteStatus.idle,
    this.mode = TravelMode.cycle,
    this.routes = const <Route>[],
    this.selectedIndex = 0,
    this.origin,
    this.stops = const <Place>[],
    this.destination,
    this.pickTarget,
    this.editingEndpoint,
    this.error,
    this.itineraries = const <TransitItinerary>[],
    this.selectedItineraryIndex = 0,
    this.transitTimeMode = TransitTimeMode.leaveNow,
    this.transitTime,
    this.transitModes = const <TransitMode>{},
    this.fewerTransfers = false,
    this.lessWalking = false,
    this.transitPreMode = TransitAccessMode.walk,
    this.transitPostMode = TransitAccessMode.walk,
    this.transitBikeMinutes = defaultTransitBikeMinutes,
    this.transitDetailOpen = false,
    this.cycling = CyclingOptions.defaults,
    this.walking = WalkingOptions.defaults,
  });

  final RouteStatus status;
  final TravelMode mode;
  final List<Route> routes;
  final int selectedIndex;
  final Place? origin;
  final List<Place> stops;
  final Place? destination;

  /// Set while the map is waiting for a long-press to fill this endpoint.
  final RouteEndpointTarget? pickTarget;

  /// The endpoint whose place picker (search UI) is open, or `null`.
  final RouteEndpointTarget? editingEndpoint;
  final AppException? error;

  /// Public-transport journeys, best first (only in [TravelMode.transit]).
  final List<TransitItinerary> itineraries;
  final int selectedItineraryIndex;
  final TransitTimeMode transitTimeMode;

  /// The requested departure/arrival time (`null` = leave now).
  final DateTime? transitTime;

  /// The transit modes the traveller prefers; empty means all.
  final Set<TransitMode> transitModes;
  final bool fewerTransfers;
  final bool lessWalking;

  /// The street mode for the access (start) and egress (end) legs of a transit
  /// journey: walk (the default) or bike.
  final TransitAccessMode transitPreMode;
  final TransitAccessMode transitPostMode;

  /// The maximum bike access/egress leg, in minutes, applied to whichever side
  /// is set to bike (MOTIS `maxPreTransitTime` / `maxPostTransitTime`).
  final int transitBikeMinutes;

  /// True while the transit journey detail (step 2) is shown instead of the
  /// journey list (step 1).
  final bool transitDetailOpen;

  /// Bicycle cost tuning for a [TravelMode.cycle] route (bicycle type, hills,
  /// surface, road and speed weighting).
  final CyclingOptions cycling;

  /// Pedestrian cost tuning for a [TravelMode.walk] route (pedestrian type,
  /// hills/lit weighting, walking speed and hiking grade).
  final WalkingOptions walking;

  Route? get selectedRoute =>
      selectedIndex >= 0 && selectedIndex < routes.length
      ? routes[selectedIndex]
      : null;

  TransitItinerary? get selectedItinerary =>
      selectedItineraryIndex >= 0 && selectedItineraryIndex < itineraries.length
      ? itineraries[selectedItineraryIndex]
      : null;

  /// Whether the sheet should present a public-transport journey.
  bool get isTransit => mode == TravelMode.transit;

  RouteState copyWith({
    RouteStatus? status,
    TravelMode? mode,
    List<Route>? routes,
    int? selectedIndex,
    Place? origin,
    List<Place>? stops,
    Place? destination,
    RouteEndpointTarget? pickTarget,
    RouteEndpointTarget? editingEndpoint,
    AppException? error,
    List<TransitItinerary>? itineraries,
    int? selectedItineraryIndex,
    TransitTimeMode? transitTimeMode,
    DateTime? transitTime,
    Set<TransitMode>? transitModes,
    bool? fewerTransfers,
    bool? lessWalking,
    TransitAccessMode? transitPreMode,
    TransitAccessMode? transitPostMode,
    int? transitBikeMinutes,
    bool? transitDetailOpen,
    CyclingOptions? cycling,
    WalkingOptions? walking,
    bool clearError = false,
    bool clearDestination = false,
    bool clearPickTarget = false,
    bool clearEditingEndpoint = false,
    bool clearTransitTime = false,
  }) => RouteState(
    status: status ?? this.status,
    mode: mode ?? this.mode,
    routes: routes ?? this.routes,
    selectedIndex: selectedIndex ?? this.selectedIndex,
    origin: origin ?? this.origin,
    stops: stops ?? this.stops,
    destination: clearDestination ? null : (destination ?? this.destination),
    pickTarget: clearPickTarget ? null : (pickTarget ?? this.pickTarget),
    editingEndpoint: clearEditingEndpoint
        ? null
        : (editingEndpoint ?? this.editingEndpoint),
    error: clearError ? null : (error ?? this.error),
    itineraries: itineraries ?? this.itineraries,
    selectedItineraryIndex:
        selectedItineraryIndex ?? this.selectedItineraryIndex,
    transitTimeMode: transitTimeMode ?? this.transitTimeMode,
    transitTime: clearTransitTime ? null : (transitTime ?? this.transitTime),
    transitModes: transitModes ?? this.transitModes,
    fewerTransfers: fewerTransfers ?? this.fewerTransfers,
    lessWalking: lessWalking ?? this.lessWalking,
    transitPreMode: transitPreMode ?? this.transitPreMode,
    transitPostMode: transitPostMode ?? this.transitPostMode,
    transitBikeMinutes: transitBikeMinutes ?? this.transitBikeMinutes,
    transitDetailOpen: transitDetailOpen ?? this.transitDetailOpen,
    cycling: cycling ?? this.cycling,
    walking: walking ?? this.walking,
  );
}

/// Plans routes between editable endpoints and draws them on the map.
class RouteController extends Notifier<RouteState> {
  StreamSubscription<LatLon>? _longPressSub;
  StreamSubscription<LatLon>? _tapSub;

  /// How close (in logical pixels) a tap must land to a route line to select it.
  static const double _routeTapTolerancePx = 22;

  /// True once the bicycle options changed without a request picking them up
  /// (a slider preview); the next committed change re-plans even if the value
  /// is unchanged from the last preview.
  bool _cyclingDirty = false;

  /// The same for the pedestrian options.
  bool _walkingDirty = false;

  /// True once the user changed a cost option; the one-shot load of the
  /// remembered options is then ignored so it never clobbers the edit.
  bool _optionsModified = false;

  @override
  RouteState build() {
    final MapService map = ref.read(mapServiceProvider);
    // React to map long-presses so a picked endpoint can be filled without the
    // UI being on screen (agents drive `route.pickOnMap` then long-press).
    _longPressSub = map.longPressStream.listen(_applyPickedPoint);
    // Tapping a drawn route alternative on the map switches to it (without
    // yanking the camera, which the user has positioned themselves).
    _tapSub = map.tapStream.listen(_selectRouteAt);
    // Restore the remembered bike/walk options in the background; the defaults
    // are on screen until they arrive.
    unawaited(_loadRouteOptions());
    ref.onDispose(() {
      unawaited(_longPressSub?.cancel());
      unawaited(_tapSub?.cancel());
    });
    return const RouteState();
  }

  /// Loads the remembered bike/walk cost options. A change made before the
  /// initial load resolves wins (see [_optionsModified]); [force] is used after
  /// [clear] so the panels keep the remembered options within a session too.
  Future<void> _loadRouteOptions({bool force = false}) async {
    final prefs = ref.read(routePreferencesProvider);
    final CyclingOptions cycling = await prefs.loadCycling();
    final WalkingOptions walking = await prefs.loadWalking();
    // The provider may have been disposed during the await (a test teardown, or
    // a hot restart); never touch its state after that.
    if (!ref.mounted) {
      return;
    }
    if (!force && _optionsModified) {
      return;
    }
    state = state.copyWith(cycling: cycling, walking: walking);
  }

  /// Plans from the current location to [destination].
  ///
  /// Pass [suggestMode] when directions are opened fresh (the place sheet's
  /// Directions pill) so the travel mode defaults to the one that suits the
  /// trip's air distance; otherwise the mode already in state is kept, so a
  /// traveller who picked walking stays on walking for the next destination.
  ///
  /// Pass [mode] to plan in an explicitly chosen travel mode; it wins over both
  /// [suggestMode] and the mode already in state, so a caller (the control
  /// channel's `route.plan mode: cycle`) can plan a long trip by bicycle even
  /// though the distance would suggest driving.
  Future<void> plan(
    Place destination, {
    bool suggestMode = false,
    TravelMode? mode,
  }) async {
    unawaited(
      ref.read(recentSearchesProvider.notifier).recordPlace(destination),
    );
    // Resolve the start from the already-tracked fix (kept live for the
    // location puck) when there is one, so the sheet opens on this very frame.
    // Without a fix we must ask the location service, which can take seconds
    // (a permission prompt, or the first GNSS fix) — so the loading state (and
    // with it the sheet and its shimmer) is committed *before* that await
    // instead of the sheet appearing only once the start is known.
    final Place? known = _trackedLocationPlace();
    state = state.copyWith(
      status: RouteStatus.loading,
      mode:
          mode ??
          (suggestMode && known != null
              ? TravelMode.suggestedForDistance(
                  known.position.distanceTo(destination.position),
                )
              : state.mode),
      origin: known,
      destination: destination,
      stops: const <Place>[],
      clearError: true,
      clearPickTarget: true,
      clearEditingEndpoint: true,
    );
    final Place? origin = known ?? await _currentLocationPlace();
    if (origin == null) {
      state = state.copyWith(
        status: RouteStatus.error,
        error: const UnknownException('Location is unavailable'),
      );
      return;
    }
    // The fix may only have landed now, so (re)pick the suggested mode with the
    // real start distance before requesting.
    state = state.copyWith(
      origin: origin,
      mode:
          mode ??
          (suggestMode
              ? TravelMode.suggestedForDistance(
                  origin.position.distanceTo(destination.position),
                )
              : state.mode),
    );
    if (state.mode.isTransit) {
      await _requestTransit();
      return;
    }
    await _request();
  }

  /// Plans a route between explicit endpoints — used by the control channel
  /// (`route.request`) and by a deep link.
  ///
  /// A null [origin] falls back to the device's current location, so
  /// `/directions?destination=…` plans "from here". [stops] are kept in order.
  Future<void> planRoute({
    required Place destination,
    Place? origin,
    List<Place> stops = const <Place>[],
    TravelMode? mode,
  }) async {
    unawaited(
      ref.read(recentSearchesProvider.notifier).recordPlace(destination),
    );
    state = state.copyWith(
      mode: mode ?? state.mode,
      stops: stops,
      destination: destination,
      status: RouteStatus.loading,
      routes: const <Route>[],
      itineraries: const <TransitItinerary>[],
      selectedItineraryIndex: 0,
      transitDetailOpen: false,
      clearError: true,
      clearPickTarget: true,
      clearEditingEndpoint: true,
    );
    final Place? start = origin ?? await _currentLocationPlace();
    if (start == null) {
      state = state.copyWith(
        status: RouteStatus.error,
        error: const UnknownException('Location is unavailable'),
      );
      return;
    }
    state = state.copyWith(origin: start);
    if (state.mode.isTransit) {
      await _requestTransit();
      return;
    }
    await _request();
  }

  Future<void> setOrigin(Place origin) async {
    state = state.copyWith(origin: origin, clearError: true);
    await _replan();
  }

  Future<void> setDestination(Place destination) async {
    state = state.copyWith(destination: destination, clearError: true);
    await _replan();
  }

  Future<void> useCurrentLocation() =>
      useCurrentLocationFor(const RouteEndpointTarget.origin());

  /// Fills [target] with the device's current position (the "Your location"
  /// row in the endpoint place picker).
  Future<void> useCurrentLocationFor(RouteEndpointTarget target) async {
    final Place? location = await _currentLocationPlace();
    if (location == null) {
      return;
    }
    await applyEndpoint(target, location);
  }

  /// Applies [place] to the endpoint named by [target]: sets the start or
  /// destination, replaces an existing stop, or appends a new one.
  Future<void> applyEndpoint(RouteEndpointTarget target, Place place) async {
    switch (target.field) {
      case RouteEndpointField.origin:
        await setOrigin(place);
      case RouteEndpointField.destination:
        await setDestination(place);
      case RouteEndpointField.stop:
        final int? index = target.stopIndex;
        if (index == null) {
          await addStop(place);
        } else {
          await setStop(index, place);
        }
    }
  }

  /// Opens the place picker (the search UI) for [target].
  void openEndpointPicker(RouteEndpointTarget target) {
    state = state.copyWith(editingEndpoint: target, clearError: true);
  }

  /// Closes the endpoint place picker.
  void closeEndpointPicker() {
    state = state.copyWith(clearEditingEndpoint: true);
  }

  void swap() {
    final Place? origin = state.origin;
    final Place? destination = state.destination;
    if (origin == null || destination == null) {
      return;
    }
    state = state.copyWith(origin: destination, destination: origin);
    unawaited(_replan());
  }

  Future<void> addStop(Place stop) async {
    state = state.copyWith(
      stops: <Place>[...state.stops, stop],
      clearError: true,
    );
    await _replan();
  }

  /// Adds the current position as a stop (the "Add stop → Your location" path).
  Future<void> addStopAtCurrentLocation() async {
    final Place? location = await _currentLocationPlace();
    if (location != null) {
      await addStop(location);
    }
  }

  /// Replaces the stop at [index] and re-plans.
  Future<void> setStop(int index, Place stop) async {
    if (index < 0 || index >= state.stops.length) {
      return;
    }
    final List<Place> stops = <Place>[...state.stops]..[index] = stop;
    state = state.copyWith(stops: stops, clearError: true);
    await _replan();
  }

  /// Removes the stop at [index] and re-plans (the row's remove button).
  Future<void> removeStopAt(int index) async {
    if (index < 0 || index >= state.stops.length) {
      return;
    }
    final List<Place> stops = <Place>[...state.stops]..removeAt(index);
    state = state.copyWith(stops: stops, clearError: true);
    await _replan();
  }

  /// Arms the map so the next long-press fills [target].
  void beginPick(RouteEndpointTarget target) {
    state = state.copyWith(pickTarget: target);
  }

  /// Selects the route alternative at [index] and redraws it highlighted.
  ///
  /// Pass `fit: false` when the selection comes from a tap on the map so the
  /// camera the user positioned stays put.
  void selectRoute(int index, {bool fit = true}) {
    if (index < 0 || index >= state.routes.length) {
      return;
    }
    state = state.copyWith(selectedIndex: index);
    _draw(state.routes, index, fit: fit);
  }

  /// Replaces the selected route without changing the camera — used after a
  /// navigation reroute so the drawn polyline matches the new route while
  /// guidance keeps the tracking camera.
  void replaceRoute(Route route) {
    state = state.copyWith(
      status: RouteStatus.data,
      routes: <Route>[route],
      selectedIndex: 0,
      clearError: true,
    );
    _draw(<Route>[route], 0, fit: false);
  }

  /// Replaces the transit journeys after a schedule re-plan during guidance and
  /// redraws the selected one, leaving the tracking camera alone (guidance owns
  /// the camera).
  void replaceTransitItineraries(
    List<TransitItinerary> itineraries,
    int index,
  ) {
    if (itineraries.isEmpty || index < 0 || index >= itineraries.length) {
      return;
    }
    state = state.copyWith(
      mode: TravelMode.transit,
      status: RouteStatus.data,
      itineraries: itineraries,
      selectedItineraryIndex: index,
      clearError: true,
    );
    _drawTransit(itineraries[index], fit: false);
  }

  Future<void> setMode(TravelMode mode) async {
    if (mode == state.mode) {
      return;
    }
    if (!mode.isTransit) {
      state = state.copyWith(
        mode: mode,
        clearError: true,
        itineraries: const <TransitItinerary>[],
        selectedItineraryIndex: 0,
        transitDetailOpen: false,
      );
      unawaited(
        ref
            .read(mapServiceProvider)
            .setTransitStopMarkers(const <TransitStopMarker>[]),
      );
      await _replan();
      return;
    }
    state = state.copyWith(
      mode: mode,
      clearError: true,
      routes: const <Route>[],
      itineraries: const <TransitItinerary>[],
      selectedItineraryIndex: 0,
      transitDetailOpen: false,
    );
    await _replan();
  }

  /// Applies bicycle cost options and re-plans; the options only affect a
  /// cycle route (they are forwarded to the router for `TravelMode.cycle`).
  ///
  /// Pass `replan: false` while a slider is being dragged so the thumb updates
  /// without firing a request per pixel. The drag's `onChangeEnd` call then
  /// re-plans once — even though the value is unchanged from the last preview —
  /// because the option set is marked dirty until a request picks it up.
  Future<void> setCyclingOptions(
    CyclingOptions options, {
    bool replan = true,
  }) async {
    if (options != state.cycling) {
      state = state.copyWith(cycling: options, clearError: true);
      _cyclingDirty = true;
      _optionsModified = true;
      unawaited(ref.read(routePreferencesProvider).saveCycling(options));
    }
    if (replan && _cyclingDirty) {
      _cyclingDirty = false;
      await _replan(silent: true);
    }
  }

  /// Applies pedestrian cost options and re-plans; the options only affect a
  /// walk route (they are forwarded to the router for `TravelMode.walk`).
  ///
  /// Pass `replan: false` while a slider is being dragged so the thumb updates
  /// without firing a request per pixel. The drag's `onChangeEnd` call then
  /// re-plans once even though the value is unchanged from the last preview.
  Future<void> setWalkingOptions(
    WalkingOptions options, {
    bool replan = true,
  }) async {
    if (options != state.walking) {
      state = state.copyWith(walking: options, clearError: true);
      _walkingDirty = true;
      _optionsModified = true;
      unawaited(ref.read(routePreferencesProvider).saveWalking(options));
    }
    if (replan && _walkingDirty) {
      _walkingDirty = false;
      await _replan(silent: true);
    }
  }

  /// Selects a public-transport journey and draws it on the map.
  void selectItinerary(int index) {
    if (index < 0 || index >= state.itineraries.length) {
      return;
    }
    state = state.copyWith(selectedItineraryIndex: index);
    _drawTransit(state.itineraries[index]);
  }

  /// Opens the step-2 detail view for the journey at [index] (selecting and
  /// drawing it too).
  void openTransitDetail(int index) {
    if (index < 0 || index >= state.itineraries.length) {
      return;
    }
    state = state.copyWith(
      selectedItineraryIndex: index,
      transitDetailOpen: true,
    );
    _drawTransit(state.itineraries[index]);
  }

  /// Returns from the journey detail to the journey list.
  void closeTransitDetail() {
    if (!state.transitDetailOpen) {
      return;
    }
    state = state.copyWith(transitDetailOpen: false);
  }

  /// Sets the departure/arrival mode and an explicit time in one re-plan (the
  /// "Depart at"/"Arrive by" picker).
  Future<void> setTransitTimeOfDay(TransitTimeMode mode, DateTime? time) async {
    if (mode == TransitTimeMode.leaveNow) {
      state = state.copyWith(
        transitTimeMode: TransitTimeMode.leaveNow,
        clearTransitTime: true,
        clearError: true,
      );
    } else {
      state = state.copyWith(
        transitTimeMode: mode,
        transitTime: time ?? state.transitTime ?? _defaultTransitTime(),
        clearError: true,
      );
    }
    await _replan();
  }

  /// Changes when the transit journey should depart/arrive and re-plans.
  Future<void> setTransitTimeMode(TransitTimeMode timeMode) async {
    final DateTime? time = timeMode == TransitTimeMode.leaveNow
        ? null
        : (state.transitTime ?? _defaultTransitTime());
    state = state.copyWith(
      transitTimeMode: timeMode,
      transitTime: time,
      clearError: true,
      clearTransitTime: time == null,
    );
    await _replan();
  }

  /// Sets an explicit departure/arrival time and re-plans.
  Future<void> setTransitTime(DateTime? time) async {
    state = state.copyWith(
      transitTime: time,
      transitTimeMode: time == null
          ? TransitTimeMode.leaveNow
          : state.transitTimeMode == TransitTimeMode.leaveNow
          ? TransitTimeMode.departAt
          : state.transitTimeMode,
      clearError: true,
      clearTransitTime: time == null,
    );
    await _replan();
  }

  /// Toggles a "Prefer" transit group (Bus/Tram/Subway/Train/Ferry).
  Future<void> toggleTransitGroup(TransitModeGroup group) async {
    final Set<TransitMode> modes = <TransitMode>{...state.transitModes};
    final bool allSelected = group.modes.every(modes.contains);
    if (allSelected) {
      modes.removeAll(group.modes);
    } else {
      modes.addAll(group.modes);
    }
    state = state.copyWith(transitModes: modes, clearError: true);
    await _replan();
  }

  Future<void> setFewerTransfers(bool value) async {
    state = state.copyWith(fewerTransfers: value, clearError: true);
    await _replan();
  }

  Future<void> setLessWalking(bool value) async {
    state = state.copyWith(lessWalking: value, clearError: true);
    await _replan();
  }

  /// Sets the street mode used to reach (access) and/or leave (egress) the
  /// transit system — walking or biking — and re-plans. A null argument leaves
  /// that side unchanged. Bike access/egress is the MOTIS `preTransitModes` /
  /// `postTransitModes`.
  ///
  /// Pass [minutes] to set the max bike leg in the same re-plan (used when the
  /// time sheet confirms a side, so enabling bike and its budget happen once).
  Future<void> setTransitAccessModes({
    TransitAccessMode? pre,
    TransitAccessMode? post,
    int? minutes,
  }) async {
    if (pre == null && post == null && minutes == null) {
      return;
    }
    state = state.copyWith(
      transitPreMode: pre,
      transitPostMode: post,
      transitBikeMinutes: minutes?.clamp(1, 240),
      clearError: true,
    );
    await _replan();
  }

  /// Applies several transit preferences at once (one re-plan, not three).
  Future<void> setTransitPreferences({
    Set<TransitMode>? modes,
    bool? fewerTransfers,
    bool? lessWalking,
    TransitAccessMode? preTransitMode,
    TransitAccessMode? postTransitMode,
    int? transitBikeMinutes,
  }) async {
    if (modes == null &&
        fewerTransfers == null &&
        lessWalking == null &&
        preTransitMode == null &&
        postTransitMode == null &&
        transitBikeMinutes == null) {
      return;
    }
    state = state.copyWith(
      transitModes: modes,
      fewerTransfers: fewerTransfers,
      lessWalking: lessWalking,
      transitPreMode: preTransitMode,
      transitPostMode: postTransitMode,
      transitBikeMinutes: transitBikeMinutes?.clamp(1, 240),
      clearError: true,
    );
    await _replan();
  }

  /// Plans a public-transport journey between explicit endpoints (used by the
  /// control channel, and by any future transit entry point).
  Future<void> planTransit({
    required Place origin,
    required Place destination,
    List<Place> stops = const <Place>[],
    TransitTimeMode timeMode = TransitTimeMode.leaveNow,
    DateTime? time,
    Set<TransitMode> preferredModes = const <TransitMode>{},
    bool fewerTransfers = false,
    bool lessWalking = false,
    TransitAccessMode preTransitMode = TransitAccessMode.walk,
    TransitAccessMode postTransitMode = TransitAccessMode.walk,
    int transitBikeMinutes = defaultTransitBikeMinutes,
  }) async {
    unawaited(
      ref.read(recentSearchesProvider.notifier).recordPlace(destination),
    );
    state = state.copyWith(
      mode: TravelMode.transit,
      origin: origin,
      destination: destination,
      stops: stops,
      status: RouteStatus.loading,
      routes: const <Route>[],
      itineraries: const <TransitItinerary>[],
      selectedItineraryIndex: 0,
      transitTimeMode: timeMode,
      transitTime: time,
      transitModes: preferredModes,
      fewerTransfers: fewerTransfers,
      lessWalking: lessWalking,
      transitPreMode: preTransitMode,
      transitPostMode: postTransitMode,
      transitBikeMinutes: transitBikeMinutes.clamp(1, 240),
      transitDetailOpen: false,
      clearError: true,
      clearPickTarget: true,
      clearEditingEndpoint: true,
      clearTransitTime: time == null,
    );
    await _requestTransit();
  }

  void clear() {
    state = const RouteState();
    _cyclingDirty = false;
    _walkingDirty = false;
    // Keep the remembered cost options after the sheet closes.
    unawaited(_loadRouteOptions(force: true));
    final MapService map = ref.read(mapServiceProvider);
    unawaited(map.setRouteLines(const <RouteLine>[]));
    unawaited(map.setTransitStopMarkers(const <TransitStopMarker>[]));
  }

  /// Re-requests the route after a failure (error-state Retry button).
  Future<void> retry() async {
    if (state.origin == null || state.destination == null) {
      return;
    }
    state = state.copyWith(status: RouteStatus.loading, clearError: true);
    if (state.mode.isTransit) {
      await _requestTransit();
    } else {
      await _request();
    }
  }

  /// Selects the route alternative nearest to a map tap, if the tap landed on
  /// (or close to) one of the drawn lines. Keeps the camera put — a tap is a
  /// highlight, not a re-zoom.
  void _selectRouteAt(LatLon point) {
    final List<Route> routes = state.routes;
    if (routes.length < 2) {
      return; // nothing to switch between
    }
    final Camera camera = ref.read(mapServiceProvider).camera;
    final double toleranceMeters = _metersForPixels(
      camera,
      _routeTapTolerancePx,
    );
    int? nearest;
    double nearestMeters = double.infinity;
    for (int i = 0; i < routes.length; i++) {
      final double distance = _distanceToPolyline(point, routes[i].geometry);
      if (distance < nearestMeters) {
        nearestMeters = distance;
        nearest = i;
      }
    }
    if (nearest != null &&
        nearest != state.selectedIndex &&
        nearestMeters <= toleranceMeters) {
      selectRoute(nearest, fit: false);
    }
  }

  /// The ground distance covered by [pixels] at [camera]'s zoom and latitude.
  static double _metersForPixels(Camera camera, double pixels) {
    final double latRadians = camera.target.latitude * math.pi / 180;
    final double zoom = camera.zoom.clamp(0.0, 22.0);
    final double metersPerPixel =
        156543.03392 * math.cos(latRadians).abs() / math.pow(2, zoom);
    return pixels * metersPerPixel;
  }

  /// The shortest distance (metres) from [point] to the polyline [line], using
  /// an equirectangular projection around [point] (plenty at map scale).
  static double _distanceToPolyline(LatLon point, List<LatLon> line) {
    if (line.isEmpty) {
      return double.infinity;
    }
    final double cosLat = math
        .cos(point.latitude * math.pi / 180)
        .abs()
        .clamp(0.01, 1.0);
    double x(LatLon q) => (q.longitude - point.longitude) * 111320 * cosLat;
    double y(LatLon q) => (q.latitude - point.latitude) * 111320;
    if (line.length == 1) {
      final double dx = x(line.first);
      final double dy = y(line.first);
      return math.sqrt(dx * dx + dy * dy);
    }
    double best = double.infinity;
    for (int i = 0; i + 1 < line.length; i++) {
      final double ax = x(line[i]);
      final double ay = y(line[i]);
      final double dx = x(line[i + 1]) - ax;
      final double dy = y(line[i + 1]) - ay;
      final double lengthSquared = dx * dx + dy * dy;
      final double t = lengthSquared <= 0
          ? 0.0
          : ((-ax * dx - ay * dy) / lengthSquared).clamp(0.0, 1.0);
      final double px = ax + dx * t;
      final double py = ay + dy * t;
      final double distance = math.sqrt(px * px + py * py);
      if (distance < best) {
        best = distance;
      }
    }
    return best;
  }

  void _applyPickedPoint(LatLon point) {
    final RouteEndpointTarget? target = state.pickTarget;
    if (target == null) {
      return;
    }
    final Place picked = Place(
      id: 'picked-${point.latitude}-${point.longitude}',
      name: 'Dropped pin',
      position: point,
    );
    state = state.copyWith(clearPickTarget: true);
    unawaited(applyEndpoint(target, picked));
  }

  /// Re-plans after an endpoint or option change.
  ///
  /// Pass `silent: true` for a cost-option tweak so the current route stays on
  /// screen while the new one is requested (no full-sheet loading refresh); a
  /// failure still surfaces as the error state.
  Future<void> _replan({bool silent = false}) async {
    if (state.origin == null || state.destination == null) {
      return;
    }
    if (!silent || state.status != RouteStatus.data) {
      state = state.copyWith(status: RouteStatus.loading);
    }
    if (state.mode.isTransit) {
      await _requestTransit();
      return;
    }
    // A silent re-plan (a cost-option tweak) keeps the camera where the user
    // put it; a real change re-fits so the new route is framed.
    await _request(fit: !silent);
  }

  Future<void> _request({bool fit = true}) async {
    final Place? origin = state.origin;
    final Place? destination = state.destination;
    if (origin == null || destination == null) {
      return;
    }
    final Result<List<Route>> result = await ref.read(requestRouteProvider)(
      waypoints: <LatLon>[
        origin.position,
        for (final Place stop in state.stops) stop.position,
        destination.position,
      ],
      mode: state.mode,
      cycling: state.mode == TravelMode.cycle ? state.cycling : null,
      walking: state.mode == TravelMode.walk ? state.walking : null,
    );
    result.fold(
      ok: (List<Route> routes) {
        state = state.copyWith(
          status: RouteStatus.data,
          routes: routes,
          selectedIndex: 0,
          clearError: true,
        );
        _draw(routes, 0, fit: fit);
      },
      err: (AppException error) => state = state.copyWith(
        status: RouteStatus.error,
        routes: const <Route>[],
        error: error,
      ),
    );
  }

  /// Plans a public-transport journey through the transit port.
  Future<void> _requestTransit() async {
    final Place? origin = state.origin;
    final Place? destination = state.destination;
    if (origin == null || destination == null) {
      return;
    }
    final Result<List<TransitItinerary>> result =
        await ref.read(requestTransitRouteProvider)(
          TransitQuery(
            origin: origin.position,
            destination: destination.position,
            stops: <LatLon>[
              for (final Place stop in state.stops) stop.position,
            ],
            timeMode: state.transitTimeMode,
            time: state.transitTime,
            preferredModes: state.transitModes,
            fewerTransfers: state.fewerTransfers,
            lessWalking: state.lessWalking,
            preTransitMode: state.transitPreMode,
            postTransitMode: state.transitPostMode,
            // The time budget only bounds a side the traveller actually bikes;
            // a walking side keeps the provider's own default.
            maxPreTransitTime: state.transitPreMode == TransitAccessMode.bike
                ? Duration(minutes: state.transitBikeMinutes)
                : null,
            maxPostTransitTime: state.transitPostMode == TransitAccessMode.bike
                ? Duration(minutes: state.transitBikeMinutes)
                : null,
          ),
        );
    result.fold(
      ok: (List<TransitItinerary> itineraries) {
        state = state.copyWith(
          status: RouteStatus.data,
          itineraries: itineraries,
          selectedItineraryIndex: 0,
          transitDetailOpen: false,
          clearError: true,
        );
        _drawTransit(itineraries.first);
      },
      err: (AppException error) => state = state.copyWith(
        status: RouteStatus.error,
        itineraries: const <TransitItinerary>[],
        transitDetailOpen: false,
        error: error,
      ),
    );
    if (state.status == RouteStatus.error) {
      unawaited(
        ref
            .read(mapServiceProvider)
            .setTransitStopMarkers(const <TransitStopMarker>[]),
      );
    }
  }

  /// Draws a public-transport journey: one line per leg, in the operator's own
  /// colour for rides, our neutral grey for a walk and the standard route colour
  /// for a bike-to/from-the-stop leg (so it reads like a Cycle route).
  void _drawTransit(TransitItinerary itinerary, {bool fit = true}) {
    ref.read(followModeProvider.notifier).disable();
    final MapService map = ref.read(mapServiceProvider);
    final List<RouteLine> lines = <RouteLine>[
      for (final TransitLeg leg in itinerary.legs)
        if (leg.geometry.length >= 2)
          RouteLine(
            points: leg.geometry,
            color: _legLineColor(leg),
            width: leg.isTransit ? 6 : 4,
            // A bike leg carries no explicit colour, so [primary] lets the map
            // pick the same emphasised route colour a Cycle route uses.
            primary: !leg.isTransit && !leg.isWalk,
          ),
    ];
    unawaited(map.setRouteLines(lines));
    unawaited(map.setTransitStopMarkers(_stopMarkersFor(itinerary)));
    final List<LatLon> geometry = itinerary.geometry;
    if (fit && geometry.length >= 2) {
      unawaited(map.fitCoordinates(geometry));
    }
  }

  /// The line colour for a leg of a transit journey: the operator's colour for a
  /// ride, our neutral grey for a walk, and `null` for a bike leg so the map
  /// resolves its standard route colour (the one a Cycle route gets).
  static int? _legLineColor(TransitLeg leg) {
    if (leg.isTransit) {
      return leg.displayColor;
    }
    return leg.isWalk ? transitWalkColor : null;
  }

  /// The stops to draw for [itinerary]: a larger circle where the traveller
  /// boards or leaves a vehicle, a small one at every stop passed through. A
  /// transfer stop is drawn once (the larger circle wins).
  static List<TransitStopMarker> _stopMarkersFor(TransitItinerary itinerary) {
    final Map<String, TransitStopMarker> byPlace =
        <String, TransitStopMarker>{};
    void add(LatLon? position, bool board, int color) {
      final LatLon? point = position;
      if (point == null) {
        return;
      }
      final String key =
          '${point.latitude.toStringAsFixed(5)},${point.longitude.toStringAsFixed(5)}';
      final TransitStopMarker? existing = byPlace[key];
      if (existing != null && (existing.isBoard || !board)) {
        return;
      }
      byPlace[key] = TransitStopMarker(
        id: key,
        position: point,
        emphasis: board ? TransitStopEmphasis.board : TransitStopEmphasis.pass,
        color: color,
      );
    }

    for (final TransitLeg leg in itinerary.legs) {
      if (!leg.isTransit) {
        continue;
      }
      final int color = leg.displayColor;
      add(leg.from.position, true, color);
      add(leg.to.position, true, color);
      for (final TransitStop stop in leg.intermediateStops) {
        add(stop.position, false, color);
      }
    }
    return List<TransitStopMarker>.unmodifiable(byPlace.values);
  }

  /// The default "Depart at" / "Arrive by" time: now, rounded up to the next
  /// five minutes.
  static DateTime _defaultTransitTime() {
    final DateTime now = DateTime.now();
    final int rounded = ((now.minute + 4) ~/ 5) * 5;
    return DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
    ).add(Duration(minutes: rounded));
  }

  /// The device's position as a directions start point, preferring the
  /// tracker's live fix (instant) and only falling back to the location service
  /// when none has arrived yet.
  Future<Place?> _currentLocationPlace() async {
    final LocationSample? tracked = ref.read(locationTrackerProvider).fix;
    final LocationSample? sample =
        tracked ?? await ref.read(locationServiceProvider).lastKnown();
    return _placeFor(sample);
  }

  /// The tracker's live fix as a start point, or `null` before one has arrived.
  Place? _trackedLocationPlace() =>
      _placeFor(ref.read(locationTrackerProvider).fix);

  static Place? _placeFor(LocationSample? sample) => sample == null
      ? null
      : Place(
          id: 'current-location',
          name: 'Your location',
          position: sample.position,
        );

  void _draw(List<Route> routes, int selectedIndex, {bool fit = true}) {
    // A route overview / preview takes camera ownership away from follow mode.
    ref.read(followModeProvider.notifier).disable();
    final MapService map = ref.read(mapServiceProvider);
    final Route? selected = selectedIndex >= 0 && selectedIndex < routes.length
        ? routes[selectedIndex]
        : null;
    // Draw the alternatives first and the chosen route last so it sits on top
    // where the routes overlap (the adapter's sort key enforces it too). The
    // colour itself is resolved by the adapter so it can follow the theme.
    final List<RouteLine> lines = <RouteLine>[
      for (int i = 0; i < routes.length; i++)
        if (i != selectedIndex) RouteLine(points: routes[i].geometry, width: 4),
    ];
    if (selected != null) {
      lines.add(RouteLine(points: selected.geometry, primary: true, width: 6));
    }
    unawaited(map.setRouteLines(lines));
    unawaited(map.setTransitStopMarkers(const <TransitStopMarker>[]));
    if (fit && selected != null && selected.geometry.isNotEmpty) {
      // Glide between alternatives instead of snapping, so switching routes
      // with the sheet's chips animates rather than jumps.
      unawaited(map.fitCoordinates(selected.geometry, animated: true));
    }
  }
}

final NotifierProvider<RouteController, RouteState> routeControllerProvider =
    NotifierProvider<RouteController, RouteState>(RouteController.new);
