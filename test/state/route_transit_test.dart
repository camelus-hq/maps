import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_map_service.dart';
import 'package:openmaps/data/fakes/fake_transit_routing_service.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/transit.dart';
import 'package:openmaps/domain/entities/transit_stop_marker.dart';
import 'package:openmaps/domain/entities/travel_mode.dart';
import 'package:openmaps/domain/ports/transit_routing_service.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/route.dart';

class _AlwaysFailingTransit implements TransitRoutingService {
  @override
  Future<List<TransitItinerary>> plan(TransitQuery query) async {
    throw const TransitFailure();
  }

  @override
  Future<List<TransitStopDeparture>> departures(
    TransitDeparturesQuery query,
  ) async {
    throw const TransitFailure();
  }

  @override
  Future<TransitStopInfo> stopInfo(TransitStopQuery query) async {
    throw const TransitFailure();
  }

  @override
  Future<TransitItinerary> trip(String tripId) async {
    throw const TransitFailure();
  }
}

class TransitFailure implements Exception {
  const TransitFailure();
}

/// Serves one fixed itinerary so a test can drive the map drawing with legs the
/// keyless fake never produces (e.g. a bike-to-the-stop access leg).
class _FixedTransit implements TransitRoutingService {
  _FixedTransit(this.itinerary);

  final TransitItinerary itinerary;

  @override
  Future<List<TransitItinerary>> plan(TransitQuery query) async =>
      <TransitItinerary>[itinerary];

  @override
  Future<List<TransitStopDeparture>> departures(TransitDeparturesQuery query) =>
      throw const TransitFailure();

  @override
  Future<TransitStopInfo> stopInfo(TransitStopQuery query) =>
      throw const TransitFailure();

  @override
  Future<TransitItinerary> trip(String tripId) => throw const TransitFailure();
}

/// Wraps the fake planner, remembering the last [TransitQuery] so a test can
/// assert what the controller forwarded to the port.
class _RecordingTransit implements TransitRoutingService {
  final FakeTransitRoutingService _inner = FakeTransitRoutingService();
  TransitQuery? last;

  @override
  Future<List<TransitItinerary>> plan(TransitQuery query) {
    last = query;
    return _inner.plan(query);
  }

  @override
  Future<List<TransitStopDeparture>> departures(TransitDeparturesQuery query) =>
      _inner.departures(query);

  @override
  Future<TransitStopInfo> stopInfo(TransitStopQuery query) =>
      _inner.stopInfo(query);

  @override
  Future<TransitItinerary> trip(String tripId) => _inner.trip(tripId);
}

void main() {
  const Place origin = Place(
    id: 'transit-origin',
    name: 'Origin',
    position: LatLon(52.52, 13.4),
  );
  const Place destination = Place(
    id: 'transit-destination',
    name: 'Destination',
    position: LatLon(52.5, 13.3),
  );

  test('planTransit fills the state and draws the selected journey', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(routeControllerProvider.notifier)
        .planTransit(origin: origin, destination: destination);

    final RouteState state = container.read(routeControllerProvider);
    expect(state.mode, TravelMode.transit);
    expect(state.isTransit, isTrue);
    expect(state.status, RouteStatus.data);
    expect(state.itineraries, hasLength(2));
    expect(state.selectedItinerary, isNotNull);
    expect(state.routes, isEmpty);

    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    // One styled line per leg: a neutral walk, a coloured ride, a neutral walk.
    expect(map.routeLines, hasLength(3));
    expect(map.routeLines.first.color, transitWalkColor);
    expect(map.routeLines[1].color, 0xFF1F6FB2); // the operator's own colour
    expect(map.routeLines[1].points.length, greaterThan(2));
    expect(map.routeLines.last.color, transitWalkColor);

    // One circle per stop: a small dot at the stop called at, larger circles
    // where the traveller boards/alights (in the line's colour).
    expect(map.transitStopMarkers, hasLength(3));
    final List<TransitStopMarker> boards = map.transitStopMarkers
        .where((TransitStopMarker marker) => marker.isBoard)
        .toList(growable: false);
    final List<TransitStopMarker> passes = map.transitStopMarkers
        .where((TransitStopMarker marker) => !marker.isBoard)
        .toList(growable: false);
    expect(boards, hasLength(2));
    expect(passes, hasLength(1));
    expect(boards.first.color, 0xFF1F6FB2);
    expect(passes.first.color, 0xFF1F6FB2);
  });

  test('a bike leg to the stop uses the standard route colour, not grey', () async {
    final DateTime base = DateTime.utc(2026, 1, 1, 12);
    final TransitItinerary bike = TransitItinerary(
      id: 'bike-access',
      startTime: base,
      endTime: base.add(const Duration(minutes: 20)),
      legs: <TransitLeg>[
        TransitLeg(
          mode: TransitMode.bike,
          from: const TransitStop(
            name: 'Start',
            position: LatLon(52.52, 13.40),
          ),
          to: const TransitStop(name: 'Board', position: LatLon(52.53, 13.41)),
          startTime: base,
          endTime: base.add(const Duration(minutes: 5)),
          duration: const Duration(minutes: 5),
          geometry: const <LatLon>[
            LatLon(52.52, 13.40),
            LatLon(52.525, 13.405),
            LatLon(52.53, 13.41),
          ],
        ),
        TransitLeg(
          mode: TransitMode.tram,
          from: const TransitStop(
            name: 'Board',
            position: LatLon(52.53, 13.41),
          ),
          to: const TransitStop(name: 'Alight', position: LatLon(52.54, 13.42)),
          startTime: base.add(const Duration(minutes: 5)),
          endTime: base.add(const Duration(minutes: 20)),
          duration: const Duration(minutes: 15),
          geometry: const <LatLon>[LatLon(52.53, 13.41), LatLon(52.54, 13.42)],
          routeShortName: 'M2',
        ),
      ],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        transitRoutingServiceProvider.overrideWithValue(_FixedTransit(bike)),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(routeControllerProvider.notifier)
        .planTransit(origin: origin, destination: destination);

    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.routeLines, hasLength(2));
    // The bike access leg carries no explicit colour and is primary, so the map
    // paints it in the same route colour as a Cycle route — not the walk grey.
    expect(map.routeLines.first.color, isNull);
    expect(map.routeLines.first.primary, isTrue);
    // The ride keeps the operator's own colour.
    expect(map.routeLines[1].color, transitModeColor(TransitMode.tram));
    expect(map.routeLines[1].primary, isFalse);
  });

  test('leaving transit clears the stop circles', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.planTransit(origin: origin, destination: destination);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.transitStopMarkers, isNotEmpty);

    await controller.setMode(TravelMode.walk);

    expect(map.transitStopMarkers, isEmpty);
  });

  test('selecting another journey redraws its geometry', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.planTransit(origin: origin, destination: destination);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    // Journey 1 draws three lines (walk, ride, walk).
    expect(map.routeLines, hasLength(3));

    controller.selectItinerary(1);

    expect(container.read(routeControllerProvider).selectedItineraryIndex, 1);
    // Journey 2 has four legs, so four lines are drawn.
    expect(map.routeLines, hasLength(4));
  });

  test(
    'opening the detail is a second step, closing returns to the list',
    () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final RouteController controller = container.read(
        routeControllerProvider.notifier,
      );
      await controller.planTransit(origin: origin, destination: destination);
      expect(
        container.read(routeControllerProvider).transitDetailOpen,
        isFalse,
      );

      controller.openTransitDetail(1);

      final RouteState opened = container.read(routeControllerProvider);
      expect(opened.transitDetailOpen, isTrue);
      expect(opened.selectedItineraryIndex, 1);
      expect(opened.selectedItinerary, isNotNull);

      controller.closeTransitDetail();
      expect(
        container.read(routeControllerProvider).transitDetailOpen,
        isFalse,
      );
    },
  );

  test('switching a planned drive route to transit plans a journey', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );

    await controller.setMode(TravelMode.drive);
    await controller.plan(destination);
    expect(container.read(routeControllerProvider).mode, TravelMode.drive);
    expect(container.read(routeControllerProvider).routes, isNotEmpty);

    await controller.setMode(TravelMode.transit);

    final RouteState state = container.read(routeControllerProvider);
    expect(state.mode, TravelMode.transit);
    expect(state.routes, isEmpty);
    expect(state.itineraries, isNotEmpty);
  });

  test('a failing planner shows an error state', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        transitRoutingServiceProvider.overrideWithValue(
          _AlwaysFailingTransit(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(routeControllerProvider.notifier)
        .planTransit(origin: origin, destination: destination);

    final RouteState state = container.read(routeControllerProvider);
    expect(state.status, RouteStatus.error);
    expect(state.itineraries, isEmpty);
    expect(state.error, isNotNull);
  });

  test('transit preferences change the request and re-plan', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.planTransit(origin: origin, destination: destination);

    await controller.setTransitPreferences(
      modes: const <TransitMode>{TransitMode.bus},
      fewerTransfers: true,
    );

    final RouteState state = container.read(routeControllerProvider);
    expect(state.transitModes, <TransitMode>{TransitMode.bus});
    expect(state.fewerTransfers, isTrue);
    expect(state.itineraries, isNotEmpty);
  });

  test(
    'transit access/egress modes default to walk and forward bikes',
    () async {
      final _RecordingTransit recording = _RecordingTransit();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          transitRoutingServiceProvider.overrideWithValue(recording),
        ],
      );
      addTearDown(container.dispose);
      final RouteController controller = container.read(
        routeControllerProvider.notifier,
      );
      await controller.planTransit(origin: origin, destination: destination);
      expect(recording.last?.preTransitMode, TransitAccessMode.walk);
      expect(recording.last?.postTransitMode, TransitAccessMode.walk);

      await controller.setTransitAccessModes(
        pre: TransitAccessMode.bike,
        post: TransitAccessMode.bike,
      );

      RouteState state = container.read(routeControllerProvider);
      expect(state.transitPreMode, TransitAccessMode.bike);
      expect(state.transitPostMode, TransitAccessMode.bike);
      // The re-plan carried the choice to the port, with the default 15-minute
      // bike budget on each side.
      expect(recording.last?.preTransitMode, TransitAccessMode.bike);
      expect(recording.last?.postTransitMode, TransitAccessMode.bike);
      expect(recording.last?.maxPreTransitTime, const Duration(minutes: 15));
      expect(recording.last?.maxPostTransitTime, const Duration(minutes: 15));
      expect(state.itineraries, isNotEmpty);

      // A longer bike leg is forwarded as a time budget.
      await controller.setTransitAccessModes(minutes: 45);
      state = container.read(routeControllerProvider);
      expect(state.transitBikeMinutes, 45);
      expect(recording.last?.maxPreTransitTime, const Duration(minutes: 45));
      expect(recording.last?.maxPostTransitTime, const Duration(minutes: 45));

      // A walking side keeps the provider default (no budget sent).
      await controller.setTransitAccessModes(post: TransitAccessMode.walk);
      expect(recording.last?.maxPreTransitTime, const Duration(minutes: 45));
      expect(recording.last?.maxPostTransitTime, isNull);
    },
  );

  test('toggling a preference group adds then removes its modes', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.planTransit(origin: origin, destination: destination);

    await controller.toggleTransitGroup(TransitModeGroup.train);
    expect(
      container.read(routeControllerProvider).transitModes,
      containsAll(TransitModeGroup.train.modes),
    );

    await controller.toggleTransitGroup(TransitModeGroup.train);
    expect(
      container
          .read(routeControllerProvider)
          .transitModes
          .intersection(TransitModeGroup.train.modes.toSet()),
      isEmpty,
    );
  });

  test('plan() honours the current transit mode', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.planTransit(origin: origin, destination: destination);

    // Planning a new destination while in transit mode must plan a journey,
    // not fall through to the street router.
    await controller.plan(destination);

    final RouteState state = container.read(routeControllerProvider);
    expect(state.mode, TravelMode.transit);
    expect(state.status, RouteStatus.data);
    expect(state.itineraries, isNotEmpty);
  });

  test('leaving transit mode clears the journeys', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.planTransit(origin: origin, destination: destination);

    await controller.setMode(TravelMode.walk);

    final RouteState state = container.read(routeControllerProvider);
    expect(state.mode, TravelMode.walk);
    expect(state.itineraries, isEmpty);
  });
}
