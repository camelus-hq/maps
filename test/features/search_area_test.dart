import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/features/map_home/screens/map_home_screen.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/search.dart';

void main() {
  testWidgets('shows "Search this area" after panning away from a browse', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final registry = container.read(commandRegistryProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MapHomeScreen()),
      ),
    );

    // "coffee" names a category, so it browses: an on-map set.
    await registry.dispatch('search.query', <String, Object?>{
      'text': 'coffee',
    });
    await tester.pump(); // let the results-fit callback record the camera
    await registry.dispatch('map.camera.set', <String, Object?>{
      'lat': 0,
      'lon': 0,
      'zoom': 4,
    });
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Search this area'), findsOneWidget);
  });

  testWidgets('opening a plain result ends the search, so the chip stays gone', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final registry = container.read(commandRegistryProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MapHomeScreen()),
      ),
    );

    // "ar" is a plain text query, so the result list stays on the search screen.
    final List<Object?> results = await registry.dispatch(
      'search.query',
      <String, Object?>{'text': 'ar'},
    ) as List<Object?>;
    await tester.pump();
    expect(container.read(searchControllerProvider).phase, SearchPhase.results);
    final Map<String, Object?> first = results.first as Map<String, Object?>;

    // Open one result: the camera replays onto the chosen place, far from where
    // the result set was fitted — the exact move that used to leave the
    // "Search this area" chip hanging over the place details.
    await registry.dispatch('place.select', <String, Object?>{
      'id': first['id'] as String,
    });
    await tester.pump(const Duration(milliseconds: 200));

    expect(container.read(searchControllerProvider).phase, SearchPhase.idle);
    expect(find.text('Search this area'), findsNothing);
  });
}
