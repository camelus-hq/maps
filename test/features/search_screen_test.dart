import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/app/app.dart';
import 'package:openmaps/core/utils/format.dart';
import 'package:openmaps/data/fakes/fake_map_service.dart';
import 'package:openmaps/data/fakes/sample_data.dart';
import 'package:openmaps/domain/entities/marker.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/state/home.dart';
import 'package:openmaps/state/place.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/saved_places.dart';
import 'package:openmaps/state/search.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

void main() {
  testWidgets('typing in search shows fake results', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Harbour Coffee'), findsOneWidget);

    // Each row leads with its own category glyph — a cafe gets a coffee cup —
    // not the generic pin.
    expect(find.byIcon(PhosphorIconsRegular.coffee), findsWidgets);
    expect(find.byIcon(Icons.place_outlined), findsNothing);
  });

  testWidgets(
    'a result shows the distance under the glyph, not in the address',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Search here'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PlayTextField), 'coffee');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      final Place coffee = SampleData.places.firstWhere(
        (Place place) => place.name == 'Harbour Coffee',
      );
      final String distance = formatDistance(
        coffee.position.distanceTo(SampleData.origin),
      );

      final Finder row = find.widgetWithText(PlayRow, 'Harbour Coffee');
      expect(row, findsOneWidget);
      // The address line carries no distance any more.
      expect(
        find.descendant(of: row, matching: find.text('Cafe · 1 Lantern Way')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.textContaining('· $distance')),
        findsNothing,
      );
      // The distance is its own line, directly below the category glyph.
      final Rect icon = tester.getRect(
        find.descendant(
          of: row,
          matching: find.byIcon(PhosphorIconsRegular.coffee),
        ),
      );
      final Rect caption = tester.getRect(
        find.descendant(of: row, matching: find.text(distance)),
      );
      expect(caption.top, greaterThanOrEqualTo(icon.bottom));
      expect((caption.center.dx - icon.center.dx).abs(), lessThan(1));
    },
  );

  testWidgets(
    'submitting a category query returns to the map with the results sheet',
    (WidgetTester tester) async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const OpenMapsApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Search here'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PlayTextField), 'coffee');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // Back on the map (not the search list), with the category sheet open and
      // the cafes pinned.
      expect(find.byType(PlayTextField), findsNothing);
      expect(find.text('Search here'), findsOneWidget);
      expect(container.read(selectedCategoryProvider), 'Cafes');
      expect(
        (container.read(mapServiceProvider) as FakeMapService).markers,
        isNotEmpty,
      );
    },
  );

  testWidgets(
    'a category query puts Show on map before the tappable category result',
    (WidgetTester tester) async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const OpenMapsApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Search here'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PlayTextField), 'coffee');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      // "Show on map" is the first menu row; the chip suggestion follows it.
      final Finder showOnMap = find.widgetWithText(PlayRow, 'Show on map');
      expect(showOnMap, findsOneWidget);
      final Rect mapIcon = tester.getRect(
        find.descendant(
          of: showOnMap,
          matching: find.byIcon(PlayIcons.mapStandard),
        ),
      );
      final Finder suggestion = find.widgetWithText(PlayRow, 'Cafes');
      expect(suggestion, findsOneWidget);
      expect(
        tester.getTopLeft(showOnMap).dy,
        lessThan(tester.getTopLeft(suggestion).dy),
      );
      final Rect firstResultIcon = tester.getRect(
        find.descendant(
          of: find.widgetWithText(PlayRow, 'Harbour Coffee'),
          matching: find.byIcon(PhosphorIconsRegular.coffee),
        ),
      );
      expect(
        (mapIcon.center.dx - firstResultIcon.center.dx).abs(),
        lessThan(5),
      );
      final Icon icon = tester.widget<Icon>(
        find.descendant(
          of: suggestion,
          matching: find.byIcon(PlayIcons.search),
        ),
      );
      expect(icon.color, isNotNull);

      await tester.tap(suggestion);
      await tester.pumpAndSettle();

      // Tapping it browses the category and returns to the map.
      expect(container.read(selectedCategoryProvider), 'Cafes');
      expect(
        (container.read(mapServiceProvider) as FakeMapService).markers,
        isNotEmpty,
      );
    },
  );

  testWidgets('selecting a result returns to the map with the place selected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Harbour Coffee'));
    await tester.pumpAndSettle();

    // Back on the map, the place-details sheet is open (its actions are shown).
    expect(find.text('Directions'), findsOneWidget);
  });

  testWidgets('"Show on map" pins the results and keeps them on selection', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    // "ar" matches several sample places and is not a category.
    await tester.enterText(find.byType(PlayTextField), 'ar');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    // A plain search list is not on the map yet.
    expect(container.read(searchControllerProvider).onMap, isFalse);
    final Finder showOnMapRow = find.widgetWithText(PlayRow, 'Show on map');
    expect(showOnMapRow, findsOneWidget);
    expect(find.widgetWithText(PlayButton, 'Show on map'), findsNothing);
    final double iconCenter = tester
        .getRect(
          find.descendant(
            of: showOnMapRow,
            matching: find.byIcon(PlayIcons.mapStandard),
          ),
        )
        .center
        .dx;
    final int rowCount = tester
        .widgetList<PlayRow>(find.byType(PlayRow))
        .length;
    for (int index = 1; index < rowCount; index++) {
      final Finder row = find.byType(PlayRow).at(index);
      final Finder icon = find
          .descendant(of: row, matching: find.byType(Icon))
          .first;
      expect(tester.getRect(icon).center.dx, iconCenter);
    }
    await tester.tap(find.text('Show on map'));
    await tester.pumpAndSettle();

    // The search screen is replaced by the results sheet over the map, and the
    // whole result set is pinned as a selectable set.
    expect(container.read(searchControllerProvider).onMap, isTrue);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    final int pins = map.markers.length;
    expect(pins, greaterThan(1));

    // Tapping a pin opens its sheet and leaves the rest of the set in place.
    map.emitMarkerTap(map.markers.first.id);
    await tester.pumpAndSettle();
    expect(container.read(selectedPlaceProvider), isNotNull);
    expect(map.markers, hasLength(pins));
    expect(map.markers.where((Marker marker) => marker.selected), hasLength(1));
  });

  testWidgets(
    'the empty search screen shows Home, Work and the recent header',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Search here'));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      // Neither slot is set yet.
      expect(find.text('Add'), findsNWidgets(2));
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('Clear recents'), findsOneWidget);
    },
  );

  testWidgets('selecting a place adds it to the recent list', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harbour Coffee'));
    await tester.pumpAndSettle();
    await container.read(recentSearchesProvider.notifier).recordQuery('pizza');

    // Reopening search shows the place in "Recent", with its category glyph,
    // alongside the text query (clock).
    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    expect(find.text('Harbour Coffee'), findsOneWidget);
    expect(find.text('pizza'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.coffee), findsWidgets);
    expect(find.byIcon(PlayIcons.recent), findsOneWidget);
  });

  testWidgets('tapping a recent place opens it on the map', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harbour Coffee'));
    await tester.pumpAndSettle();

    // Reopen search and tap the recent row: it must open the place again
    // (a recent place is resolvable even though it is not bookmarked).
    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harbour Coffee'));
    await tester.pumpAndSettle();

    expect(find.text('Directions'), findsOneWidget);
    expect(find.text('Harbour Coffee'), findsOneWidget);
  });

  testWidgets('"Add" under Home picks a place and saves it', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add').first); // Home
    await tester.pumpAndSettle();
    expect(find.text('Set home'), findsOneWidget);

    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harbour Coffee'));
    await tester.pumpAndSettle();

    expect(container.read(savedPlacesProvider).home?.name, 'Harbour Coffee');
  });

  testWidgets('"Clear recents" empties the list', (WidgetTester tester) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(container.read(recentSearchesProvider), isNotEmpty);
    await container.read(recentSearchesProvider.notifier).clear();
    await tester.pumpAndSettle();
    expect(container.read(recentSearchesProvider), isEmpty);
  });
}
