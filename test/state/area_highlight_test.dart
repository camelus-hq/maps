import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/place_kind.dart';
import 'package:openmaps/domain/ports/map_service.dart';
import 'package:openmaps/domain/ports/search_service.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/ports.dart';

/// Selecting an area result must outline it and fit the camera to it, instead
/// of dropping a pin at the centre; a point result keeps the old behaviour.
void main() {
  const Place berlin = Place(
    id: 'relation/62422',
    name: 'Berlin',
    position: LatLon(52.52, 13.405),
    kind: PlaceKind.city,
    bounds: LatLonBounds(north: 52.67, south: 52.34, east: 13.76, west: 13.09),
  );
  const Place cafe = Place(
    id: 'node/1',
    name: 'Harbour Coffee',
    position: LatLon(52.521, 13.407),
  );

  ProviderContainer container() {
    final ProviderContainer c = ProviderContainer(
      overrides: <Override>[
        searchServiceProvider.overrideWith((Ref ref) => _FakeSearch()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('selecting a city highlights its bounds and fits the camera', () async {
    final ProviderContainer c = container();
    final registry = c.read(commandRegistryProvider);

    await registry.dispatch('search.query', <String, Object?>{
      'text': 'berlin',
    });
    await registry.dispatch('place.select', <String, Object?>{'id': berlin.id});

    final MapService map = c.read(mapServiceProvider);
    expect(map.areaHighlight, isNotNull);
    expect(map.areaHighlight?.areas, isNotEmpty);
    expect(map.markers, isEmpty, reason: 'an area is not pinned at its centre');
    expect(map.camera.target.latitude, closeTo(52.505, 0.001));
    expect(map.camera.target.longitude, closeTo(13.425, 0.001));
  });

  test('a point result clears the outline and drops a pin', () async {
    final ProviderContainer c = container();
    final registry = c.read(commandRegistryProvider);

    await registry.dispatch('search.query', <String, Object?>{
      'text': 'berlin',
    });
    await registry.dispatch('place.select', <String, Object?>{'id': berlin.id});
    expect(c.read(mapServiceProvider).areaHighlight, isNotNull);

    await registry.dispatch('search.query', <String, Object?>{
      'text': 'harbour',
    });
    await registry.dispatch('place.select', <String, Object?>{'id': cafe.id});

    final MapService map = c.read(mapServiceProvider);
    expect(map.areaHighlight, isNull);
    expect(map.markers, hasLength(1));
    expect(map.markers.single.id, cafe.id);
    expect(map.markers.single.selected, isTrue);
  });

  test('clearing the selected place clears the outline', () async {
    final ProviderContainer c = container();
    final registry = c.read(commandRegistryProvider);

    await registry.dispatch('search.query', <String, Object?>{
      'text': 'berlin',
    });
    await registry.dispatch('place.select', <String, Object?>{'id': berlin.id});
    expect(c.read(mapServiceProvider).areaHighlight, isNotNull);

    await registry.dispatch('place.clear', const <String, Object?>{});
    expect(c.read(mapServiceProvider).areaHighlight, isNull);
  });
}

/// Returns the region result for a "berlin" query and the point result for
/// anything else.
class _FakeSearch implements SearchService {
  @override
  Future<List<Place>> search(
    String query, {
    LatLon? proximity,
    LatLonBounds? bounds,
  }) async {
    return query.toLowerCase().contains('berlin')
        ? const <Place>[_berlin]
        : const <Place>[_cafe];
  }

  @override
  Future<List<Place>> nearbyCategory(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
    int limit = 10,
  }) async => const <Place>[];
}

const Place _berlin = Place(
  id: 'relation/62422',
  name: 'Berlin',
  position: LatLon(52.52, 13.405),
  kind: PlaceKind.city,
  bounds: LatLonBounds(north: 52.67, south: 52.34, east: 13.76, west: 13.09),
);

const Place _cafe = Place(
  id: 'node/1',
  name: 'Harbour Coffee',
  position: LatLon(52.521, 13.407),
);
