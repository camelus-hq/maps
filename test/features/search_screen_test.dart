import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/app/app.dart';
import 'package:openmaps/core/utils/format.dart';
import 'package:openmaps/data/fakes/fake_map_service.dart';
import 'package:openmaps/data/fakes/fake_search_service.dart';
import 'package:openmaps/data/fakes/sample_data.dart';
import 'package:openmaps/domain/entities/app_settings.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';
import 'package:openmaps/domain/entities/marker.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/ports/search_service.dart';
import 'package:openmaps/features/common/result_row_skeleton.dart';
import 'package:openmaps/features/common/shimmer.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/state/home.dart';
import 'package:openmaps/state/place.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/saved_places.dart';
import 'package:openmaps/state/search.dart';
import 'package:openmaps/state/settings.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// A [SearchService] whose text search can be held open, so a query can be kept
/// in its loading state on demand.
class _GatedSearchService implements SearchService {
  final Completer<void> _gate = Completer<void>();
  final SearchService _inner = const FakeSearchService();

  /// When true, [search] waits for [release].
  bool gate = false;

  void release() => _gate.complete();

  @override
  Future<List<Place>> search(
    String query, {
    LatLon? proximity,
    LatLonBounds? bounds,
  }) async {
    if (gate) {
      await _gate.future;
    }
    return _inner.search(query, proximity: proximity, bounds: bounds);
  }

  @override
  Future<List<Place>> nearbyCategory(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
    int limit = 10,
  }) => _inner.nearbyCategory(
    categoryId,
    proximity: proximity,
    bounds: bounds,
    limit: limit,
  );
}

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
    expect(container.read(searchControllerProvider).phase, SearchPhase.results);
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
    expect(container.read(searchControllerProvider).phase, SearchPhase.browse);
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

  testWidgets('an empty search shows skeletons, not a spinner, while loading', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        searchServiceProvider.overrideWithValue(
          _GatedSearchService()..gate = true,
        ),
      ],
    );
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
    // Nothing is on screen yet, so the skeleton shows at once; pump past the
    // debounce so the (gated) request is actually in flight.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(ResultRowSkeleton), findsWidgets);
    expect(find.byType(Shimmer), findsWidgets);
    expect(find.byType(PlaySpinner), findsNothing);
  });

  testWidgets('a slow search keeps the old results, then shows skeletons', (
    WidgetTester tester,
  ) async {
    final _GatedSearchService service = _GatedSearchService();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[searchServiceProvider.overrideWithValue(service)],
    );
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

    // A first search answers at once, putting results on screen.
    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Harbour Coffee'), findsOneWidget);
    expect(find.text('Show on map'), findsOneWidget);

    // The next update is gated, so it hangs once the debounce elapses.
    service.gate = true;
    await tester.enterText(find.byType(PlayTextField), 'green');
    // During the debounce the old results stay, with no skeleton in sight.
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Harbour Coffee'), findsOneWidget);
    expect(find.byType(ResultRowSkeleton), findsNothing);
    // The request is in flight but still within its grace, so the results hold.
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Harbour Coffee'), findsOneWidget);
    expect(find.byType(ResultRowSkeleton), findsNothing);
    // The list keeps its shape throughout: "Show on map" does not pop out.
    expect(find.text('Show on map'), findsOneWidget);
    // Once the grace runs out, the skeleton takes over.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ResultRowSkeleton), findsWidgets);
    expect(find.byType(PlaySpinner), findsNothing);
    expect(find.text('Harbour Coffee'), findsNothing);
    expect(find.text('Show on map'), findsNothing);
  });

  testWidgets('a search that answers within the grace swaps results silently', (
    WidgetTester tester,
  ) async {
    final _GatedSearchService service = _GatedSearchService();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[searchServiceProvider.overrideWithValue(service)],
    );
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
    expect(find.text('Harbour Coffee'), findsOneWidget);

    // A direct submit skips the debounce, so it is in flight immediately; hold
    // it just inside the grace.
    service.gate = true;
    unawaited(
      container.read(searchControllerProvider.notifier).submitText('green'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Harbour Coffee'), findsOneWidget);
    expect(find.byType(ResultRowSkeleton), findsNothing);

    // Answering before the grace elapses swaps the results with no skeleton.
    service.release();
    await tester.pumpAndSettle();
    expect(find.byType(ResultRowSkeleton), findsNothing);
    expect(find.text('Green Market'), findsOneWidget);
  });

  testWidgets('the part of a result that matched the query is bold', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search here'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(PlayTextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    // The name is a rich span whose "Coffee" run is heavier than the rest.
    final Text title = tester.widget<Text>(find.text('Harbour Coffee'));
    final List<TextSpan> spans = (title.textSpan! as TextSpan).children!
        .cast<TextSpan>()
        .toList();
    expect(
      spans
          .firstWhere((TextSpan span) => span.text == 'Coffee')
          .style
          ?.fontWeight,
      FontWeight.w700,
    );
    expect(
      spans.firstWhere((TextSpan span) => span.text == 'Harbour ').style,
      isNull,
    );
  });

  testWidgets('the highlight follows the typed text before the debounce', (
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

    // Retype, then pump only inside the debounce window: the results are still
    // the old ones, but the bold already follows the new text.
    await tester.enterText(find.byType(PlayTextField), 'Harbour');
    await tester.pump(const Duration(milliseconds: 100));

    final Text title = tester.widget<Text>(find.text('Harbour Coffee'));
    final List<TextSpan> spans = (title.textSpan! as TextSpan).children!
        .cast<TextSpan>()
        .toList();
    expect(
      spans
          .firstWhere((TextSpan span) => span.text == 'Harbour')
          .style
          ?.fontWeight,
      FontWeight.w700,
    );
    expect(
      spans.firstWhere((TextSpan span) => span.text == ' Coffee').style,
      isNull,
    );
  });

  testWidgets('a category query in the target language suggests the chip', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(settingsProvider.notifier)
        .setLanguage(AppLanguage.german);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hier suchen'));
    await tester.pumpAndSettle();
    // "Tankstellen" is the German name for the "Gas stations" category; the
    // English synonyms alone would not resolve it.
    await tester.enterText(find.byType(PlayTextField), 'Tankstellen');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    final Finder suggestion = find.widgetWithText(PlayRow, 'Tankstellen');
    expect(suggestion, findsOneWidget);
    expect(
      find.descendant(of: suggestion, matching: find.byIcon(PlayIcons.search)),
      findsOneWidget,
    );

    // Tapping it browses the same category as the English name would.
    await tester.tap(suggestion);
    await tester.pumpAndSettle();
    expect(container.read(selectedCategoryProvider), 'Gas stations');
    expect(
      (container.read(mapServiceProvider) as FakeMapService).markers,
      isNotEmpty,
    );
  });
}
