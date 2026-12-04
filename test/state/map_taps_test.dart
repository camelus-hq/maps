import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_map_service.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/marker.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/home.dart';
import 'package:openmaps/state/map_taps.dart';
import 'package:openmaps/state/place.dart';
import 'package:openmaps/state/ports.dart';

/// A tap on a result marker selects that place; a plain search clears the other
/// pins while a category browse keeps them (only the tapped one is flagged as
/// selected); a tap on a map POI opens its details without moving the camera.
void main() {
  ProviderContainer makeContainer() {
    final ProviderContainer container = ProviderContainer();
    // Keep the controller subscribed to the map streams.
    final ProviderSubscription<void> watch = container.listen(
      mapTapProvider,
      (_, _) {},
    );
    addTearDown(watch.close);
    addTearDown(container.dispose);
    return container;
  }

  test('a marker tap in a plain search clears the other pins', () async {
    final ProviderContainer container = makeContainer();
    final registry = container.read(commandRegistryProvider);
    // "ar" is a plain text query, not a category, so it stays a search list.
    final List<Object?> results = await registry.dispatch(
      'search.query',
      <String, Object?>{'text': 'ar'},
    ) as List<Object?>;
    expect(container.read(selectedCategoryProvider), isNull);
    final Map<String, Object?> first = results.first as Map<String, Object?>;
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.markers, hasLength(results.length));

    map.emitMarkerTap(first['id']! as String);
    await pumpEventQueue();
    expect(container.read(selectedPlaceProvider)?.id, first['id']);
    expect(map.markers, hasLength(1));
    expect(map.markers.single.id, first['id']);
    expect(map.markers.single.selected, isTrue);
  });

  test('a marker tap in a category browse keeps the other pins', () async {
    final ProviderContainer container = makeContainer();
    final registry = container.read(commandRegistryProvider);
    final List<Object?> results = await registry.dispatch(
      'search.query',
      <String, Object?>{'text': 'coffee'},
    ) as List<Object?>;
    expect(container.read(selectedCategoryProvider), isNotNull);
    final Map<String, Object?> first = results.first as Map<String, Object?>;
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.markers, hasLength(results.length));

    map.emitMarkerTap(first['id']! as String);
    await pumpEventQueue();
    expect(container.read(selectedPlaceProvider)?.id, first['id']);

    // Every browse pin stays on the map; only the tapped one is highlighted.
    final List<Marker> markers = map.markers;
    expect(markers, hasLength(results.length));
    expect(markers.where((Marker m) => m.selected), hasLength(1));
    expect(markers.firstWhere((Marker m) => m.selected).id, first['id']);
  });

  test('a POI tap opens its details and leaves the pins alone', () async {
    final ProviderContainer container = makeContainer();
    final registry = container.read(commandRegistryProvider);
    final List<Object?> results = await registry.dispatch(
      'search.query',
      <String, Object?>{'text': 'ar'},
    ) as List<Object?>;
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.markers, hasLength(results.length));

    const Place poi = Place(
      id: 'map:poi',
      name: 'Map POI',
      position: LatLon(52.5, 13.4),
    );
    map.emitPoiTap(poi);
    await pumpEventQueue();
    expect(container.read(selectedPlaceProvider)?.name, 'Map POI');
    expect(map.markers, hasLength(results.length));
  });
}
