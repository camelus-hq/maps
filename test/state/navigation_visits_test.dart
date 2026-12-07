import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/place_visit.dart';
import 'package:openmaps/domain/entities/review_place.dart';
import 'package:openmaps/domain/entities/travel_mode.dart';
import 'package:openmaps/state/navigation.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/route.dart';

void main() {
  const Place origin = Place(
    id: 'current-location',
    name: 'Your location',
    position: LatLon(52.50, 13.40),
  );
  const Place cafe = Place(
    id: 'node/1',
    name: 'Café',
    position: LatLon(52.53, 13.42),
    category: 'cafe',
  );
  const Place house = Place(
    id: 'way/2',
    name: '12 Main St',
    position: LatLon(52.53, 13.42),
  );

  /// Plans a route to [destination], drives it to arrival and lets the
  /// fire-and-forget visit recording land.
  Future<void> arrive(
    ProviderContainer container,
    Place destination, {
    bool stopEarly = false,
  }) async {
    await container
        .read(routeControllerProvider.notifier)
        .planRoute(destination: destination, origin: origin);
    final RouteState planned = container.read(routeControllerProvider);
    final NavigationController nav = container.read(
      navigationControllerProvider.notifier,
    );
    nav.start(planned.selectedRoute!, mode: TravelMode.cycle);
    if (stopEarly) {
      nav.step(meters: 100);
      nav.stop();
    } else {
      NavState state = container.read(navigationControllerProvider);
      for (int i = 0; i < 200 && state.status == NavStatus.navigating; i++) {
        nav.step(meters: 1000);
        state = container.read(navigationControllerProvider);
      }
      expect(state.status, NavStatus.arrived);
    }
    await Future<void>.delayed(Duration.zero);
  }

  test('arriving records the destination as a pending review visit', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await arrive(container, cafe);

    final List<PlaceVisit> visits = await container
        .read(placeVisitsRepositoryProvider)
        .pendingVisits();
    expect(visits, hasLength(1));
    expect(visits.single.placeId, 'node/1');
    expect(visits.single.name, 'Café');
    expect(visits.single.category, 'cafe');
  });

  test('stopping early does not record a visit', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await arrive(container, cafe, stopEarly: true);

    expect(
      await container.read(placeVisitsRepositoryProvider).pendingVisits(),
      isEmpty,
    );
  });

  test('arriving at a house/address records nothing', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await arrive(container, house);

    expect(
      await container.read(placeVisitsRepositoryProvider).pendingVisits(),
      isEmpty,
    );
  });

  test('an already-reviewed destination records nothing', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(placeVisitsRepositoryProvider)
        .markReviewed(ReviewPlace.keyFor(cafe.id));

    await arrive(container, cafe);

    expect(
      await container.read(placeVisitsRepositoryProvider).pendingVisits(),
      isEmpty,
    );
  });
}
