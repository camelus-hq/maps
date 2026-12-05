import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_route_preferences.dart';
import 'package:openmaps/domain/entities/cycling_options.dart';
import 'package:openmaps/domain/entities/walking_options.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/route.dart';

void main() {
  ProviderContainer containerWith(FakeRoutePreferences store) {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[routePreferencesProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('restores the remembered bike/walk options on startup', () async {
    final FakeRoutePreferences store = FakeRoutePreferences()
      ..cycling = const CyclingOptions(
        bicycleType: BicycleType.mountain,
        useHills: 0.9,
      )
      ..walking = const WalkingOptions(
        pedestrianType: PedestrianType.wheelchair,
        useLit: 1,
      );
    final ProviderContainer container = containerWith(store);

    // The load runs in the background at build; let it resolve.
    container.read(routeControllerProvider);
    await Future<void>.delayed(Duration.zero);

    final RouteState state = container.read(routeControllerProvider);
    expect(state.cycling.bicycleType, BicycleType.mountain);
    expect(state.cycling.useHills, 0.9);
    expect(state.walking.pedestrianType, PedestrianType.wheelchair);
    expect(state.walking.useLit, 1);
  });

  test('changing options writes them back for the next run', () async {
    final FakeRoutePreferences store = FakeRoutePreferences();
    final ProviderContainer container = containerWith(store);
    await Future<void>.delayed(Duration.zero);
    final RouteController controller = container.read(
      routeControllerProvider.notifier,
    );

    await controller.setCyclingOptions(const CyclingOptions(useRoads: 0.8));
    await controller.setWalkingOptions(const WalkingOptions(useHills: 0.7));

    expect(store.cycling.useRoads, 0.8);
    expect(store.cyclingSaves, 1);
    expect(store.walking.useHills, 0.7);
    expect(store.walkingSaves, 1);
  });

  test('clearing the route keeps the remembered options', () async {
    final FakeRoutePreferences store = FakeRoutePreferences()
      ..walking = const WalkingOptions(pedestrianType: PedestrianType.blind);
    final ProviderContainer container = containerWith(store);
    await Future<void>.delayed(Duration.zero);

    container.read(routeControllerProvider.notifier).clear();
    await Future<void>.delayed(Duration.zero);

    expect(
      container.read(routeControllerProvider).walking.pedestrianType,
      PedestrianType.blind,
    );
  });
}
