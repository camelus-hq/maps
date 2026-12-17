import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/app/app.dart';
import 'package:openmaps/core/utils/format.dart';
import 'package:openmaps/data/fakes/fake_search_service.dart';
import 'package:openmaps/data/fakes/sample_data.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';
import 'package:openmaps/domain/entities/location_sample.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/ports/location_service.dart';
import 'package:openmaps/domain/ports/search_service.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/state/location.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/search.dart';

/// A [LocationService] whose position stream a test drives, so the user can
/// "move" from one fix to another.
class _ControllableLocationService implements LocationService {
  final StreamController<LocationSample> _controller =
      StreamController<LocationSample>.broadcast();
  LocationSample? _last;

  @override
  Future<LocationSample?> lastKnown() async => _last;

  @override
  Stream<LocationSample> positionStream() => _controller.stream;

  @override
  Stream<bool> availabilityStream() => Stream<bool>.value(true);

  void emit(LocationSample sample) {
    _last = sample;
    _controller.add(sample);
  }

  Future<void> dispose() => _controller.close();
}

/// A [SearchService] that records the proximity each query was biased to.
class _RecordingSearchService implements SearchService {
  final List<LatLon?> proximities = <LatLon?>[];
  final SearchService _inner = const FakeSearchService();

  LatLon? get lastProximity => proximities.isEmpty ? null : proximities.last;

  @override
  Future<List<Place>> search(
    String query, {
    LatLon? proximity,
    LatLonBounds? bounds,
  }) {
    proximities.add(proximity);
    return _inner.search(query, proximity: proximity, bounds: bounds);
  }

  @override
  Future<List<Place>> nearbyCategory(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
    int limit = 10,
  }) {
    proximities.add(proximity);
    return _inner.nearbyCategory(
      categoryId,
      proximity: proximity,
      bounds: bounds,
      limit: limit,
    );
  }
}

const LocationSample _atA = LocationSample(position: LatLon(52.52, 13.405));
const LocationSample _atB = LocationSample(position: LatLon(52.60, 13.50));

void main() {
  late _ControllableLocationService location;
  late _RecordingSearchService search;
  late ProviderContainer container;

  setUp(() {
    location = _ControllableLocationService();
    search = _RecordingSearchService();
    container = ProviderContainer(
      overrides: <Override>[
        locationServiceProvider.overrideWithValue(location),
        searchServiceProvider.overrideWithValue(search),
      ],
    );
    // Open the shared tracker so its position stream is subscribed before a
    // fix is emitted (a broadcast stream drops events with no listener).
    container.read(locationTrackerProvider);
  });

  tearDown(() async {
    container.dispose();
    await location.dispose();
  });

  /// Delivers an emitted fix to the tracker.
  Future<void> moveTo(LocationSample sample) async {
    location.emit(sample);
    await Future<void>.delayed(Duration.zero);
  }

  test('a text search is biased to the live position, not the first fix', () async {
    await moveTo(_atA);
    await container
        .read(searchControllerProvider.notifier)
        .submitText('coffee');
    expect(search.lastProximity, _atA.position);

    // The user drives across town; the next search must use where they are now.
    await moveTo(_atB);
    await container.read(searchControllerProvider.notifier).submitText('pizza');
    expect(search.lastProximity, _atB.position);
  });

  test('a category browse is biased to the live position', () async {
    await moveTo(_atA);
    await container.read(searchControllerProvider.notifier).submit('coffee');
    expect(search.lastProximity, _atA.position);

    await moveTo(_atB);
    await container.read(searchControllerProvider.notifier).submit('coffee');
    expect(search.lastProximity, _atB.position);
  });

  testWidgets('result distances follow the user as they move', (
    WidgetTester tester,
  ) async {
    final Place coffee = SampleData.places.firstWhere(
      (Place place) => place.name == 'Harbour Coffee',
    );
    final _ControllableLocationService service = _ControllableLocationService();
    addTearDown(service.dispose);
    final ProviderContainer scope = ProviderContainer(
      overrides: <Override>[locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(scope.dispose);

    // The tracker seeds from the last known fix, so it is already at A when
    // the app first reads it.
    service.emit(_atA);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: scope, child: const OpenMapsApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    final String near = formatDistance(
      coffee.position.distanceTo(_atA.position),
    );
    expect(find.text(near), findsOneWidget);

    // The user moves; the row's distance must recompute from the new fix.
    service.emit(_atB);
    await tester.pump();
    await tester.pump();

    final String far = formatDistance(
      coffee.position.distanceTo(_atB.position),
    );
    expect(far, isNot(near));
    expect(find.text(far), findsOneWidget);
    expect(find.text(near), findsNothing);
  });
}
