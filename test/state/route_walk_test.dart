import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/cycling_options.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/route.dart';
import 'package:openmaps/domain/entities/travel_mode.dart';
import 'package:openmaps/domain/entities/walking_options.dart';
import 'package:openmaps/domain/ports/routing_service.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/route.dart';

/// Records the walking options each request carries.
class _RecordingRoutingService implements RoutingService {
  final List<WalkingOptions?> received = <WalkingOptions?>[];

  @override
  Future<List<Route>> route({
    required List<LatLon> waypoints,
    required TravelMode mode,
    CyclingOptions? cycling,
    WalkingOptions? walking,
  }) async {
    received.add(walking);
    return const <Route>[
      Route(
        legs: <Leg>[],
        distanceMeters: 1000,
        duration: Duration(minutes: 12),
        geometry: <LatLon>[LatLon(52.5, 13.4), LatLon(52.51, 13.41)],
      ),
    ];
  }
}

void main() {
  const Place destination = Place(
    id: 'walk-destination',
    name: 'Tiergarten',
    position: LatLon(52.5145, 13.35),
  );

  ProviderContainer containerWith(_RecordingRoutingService service) {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[routingServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('switching to walk plans with the current walk options', () async {
    final _RecordingRoutingService service = _RecordingRoutingService();
    final ProviderContainer container = containerWith(service);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.plan(destination);
    service.received.clear();

    await controller.setMode(TravelMode.walk);

    expect(container.read(routeControllerProvider).mode, TravelMode.walk);
    expect(service.received.last, WalkingOptions.defaults);
  });

  test('setWalkingOptions stores the options and re-plans', () async {
    final _RecordingRoutingService service = _RecordingRoutingService();
    final ProviderContainer container = containerWith(service);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.plan(destination);
    await controller.setMode(TravelMode.walk);
    service.received.clear();

    const WalkingOptions next = WalkingOptions(
      pedestrianType: PedestrianType.wheelchair,
      useLit: 1,
      maxHikingDifficulty: 3,
    );
    await controller.setWalkingOptions(next);

    expect(container.read(routeControllerProvider).walking, next);
    expect(service.received.last, next);
  });

  test('replan:false updates the state without a request', () async {
    final _RecordingRoutingService service = _RecordingRoutingService();
    final ProviderContainer container = containerWith(service);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.plan(destination);
    await controller.setMode(TravelMode.walk);
    service.received.clear();

    await controller.setWalkingOptions(
      const WalkingOptions(useHills: 0.9),
      replan: false,
    );

    expect(container.read(routeControllerProvider).walking.useHills, 0.9);
    expect(service.received, isEmpty);
  });

  test('a slider preview then its release re-plans once', () async {
    final _RecordingRoutingService service = _RecordingRoutingService();
    final ProviderContainer container = containerWith(service);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.plan(destination);
    await controller.setMode(TravelMode.walk);
    service.received.clear();

    // Drag: preview without a request.
    await controller.setWalkingOptions(
      const WalkingOptions(useHills: 0.6),
      replan: false,
    );
    expect(service.received, isEmpty);

    // Release with the same value still re-plans (the option is dirty).
    await controller.setWalkingOptions(const WalkingOptions(useHills: 0.6));
    expect(service.received, hasLength(1));
    expect(service.received.single?.useHills, 0.6);
  });

  test('cycle and drive never forward the walking options', () async {
    final _RecordingRoutingService service = _RecordingRoutingService();
    final ProviderContainer container = containerWith(service);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );
    await controller.plan(destination);

    await controller.setMode(TravelMode.walk);
    expect(service.received.last, isNotNull);

    await controller.setMode(TravelMode.drive);
    expect(service.received.last, isNull);
  });
}
