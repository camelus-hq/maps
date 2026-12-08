import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/app/app.dart';
import 'package:openmaps/data/fakes/fake_map_service.dart';
import 'package:openmaps/data/fakes/fake_place_visits_repository.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';
import 'package:openmaps/domain/entities/marker.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/place_visit.dart';
import 'package:openmaps/domain/ports/search_service.dart';
import 'package:openmaps/features/common/place_result_icon.dart';
import 'package:openmaps/features/common/shimmer.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/features/map_home/widgets/category_results_sheet.dart';
import 'package:openmaps/features/map_home/widgets/map_surface_placeholder.dart';
import 'package:openmaps/features/map_home/widgets/search_bar_pill.dart';
import 'package:openmaps/features/place_details/widgets/place_details_sheet.dart';
import 'package:openmaps/features/reviews/widgets/write_review_sheet.dart';
import 'package:openmaps/state/home.dart';
import 'package:openmaps/state/place.dart';
import 'package:openmaps/state/ports.dart';

/// A [SearchService] that never finds a category place, so the browse runs its
/// whole radius ladder and ends empty.
class _EmptySearchService implements SearchService {
  const _EmptySearchService();

  @override
  Future<List<Place>> search(
    String query, {
    LatLon? proximity,
    LatLonBounds? bounds,
  }) async => const <Place>[];

  @override
  Future<List<Place>> nearbyCategory(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
    int limit = 10,
  }) async => const <Place>[];
}

/// A [SearchService] whose category browse never settles, so the results sheet
/// stays in its loading state.
class _PendingSearchService implements SearchService {
  @override
  Future<List<Place>> search(
    String query, {
    LatLon? proximity,
    LatLonBounds? bounds,
  }) async => const <Place>[];

  @override
  Future<List<Place>> nearbyCategory(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
    int limit = 10,
  }) => Completer<List<Place>>().future;
}

void main() {
  testWidgets('map home renders the shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    expect(find.text('Search here'), findsOneWidget);
    // 'Explore' now labels both the feed header and the bottom-nav destination.
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Contribute'), findsOneWidget);
    // The pinned chip row, in order, followed by the settings chip.
    // (`find.text` also sees offstage chips in the horizontal list.)
    expect(find.text('Parks'), findsOneWidget);
    expect(find.text('Cafes'), findsOneWidget);
    expect(find.text('Water fountain'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Toilets'), findsOneWidget);
    expect(find.byIcon(PlayIcons.tune, skipOffstage: false), findsOneWidget);
    // The search pill carries logo/mic/avatar slots and the chips carry icons.
    // The default keyless build is signed in, so the account slot is the
    // profile avatar, not the signed-out person glyph.
    expect(find.byIcon(PlayIcons.microphone), findsOneWidget);
    expect(find.byType(PlayAvatar), findsOneWidget);
    // The signed-out glyph only appears in the search bar (the nav bar's "You"
    // uses the same Phosphor glyph, so scope the check to the pill).
    expect(
      find.descendant(
        of: find.byType(SearchBarPill),
        matching: find.byIcon(PlayIcons.user),
      ),
      findsNothing,
    );
    // Chips paint the shared place-result glyph (one source of truth).
    expect(find.byIcon(placeResultIcon('park')), findsOneWidget);
    expect(find.byIcon(placeResultIcon('cafe')), findsOneWidget);
  });

  testWidgets('the soft keyboard does not resize the map', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    final Size atRest = tester.getSize(find.byType(MapSurfacePlaceholder));
    final double logicalHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    // Sanity: the map fills the whole window before the keyboard appears.
    expect(atRest.height, logicalHeight);

    // A keyboard covering the bottom third of the screen (physical pixels).
    tester.view.viewInsets = FakeViewPadding(
      bottom: logicalHeight / 3 * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    // The map must not move or shrink — the map-home Scaffold opts out of
    // resizing for the keyboard so a native Mapbox view stays put.
    expect(tester.getSize(find.byType(MapSurfacePlaceholder)), atRest);
  });

  testWidgets('bottom navigation switches the home feed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OpenMapsApp()));
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsWidgets);

    await tester.tap(find.text('Contribute'));
    await tester.pumpAndSettle();
    expect(find.text('Contributions are not available yet'), findsOneWidget);

    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    expect(find.text('Saved places'), findsOneWidget);
  });

  testWidgets('a category chip selects, keeps the map and pins the results', (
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

    final Finder chip = find.widgetWithText(PlayChip, 'Cafes');
    await tester.tap(chip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));

    // Still on the map (no search screen), with the category sheet open, the
    // chip selected and the cafe pins drawn on the map.
    expect(find.byType(PlayTextField), findsNothing);
    expect(find.text('Search here'), findsOneWidget);
    expect(container.read(selectedCategoryProvider), 'Cafes');
    expect(tester.widget<PlayChip>(chip).selected, isTrue);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.markers, isNotEmpty);

    // Tapping it again deselects and clears the pins.
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(container.read(selectedCategoryProvider), isNull);
    expect(tester.widget<PlayChip>(chip).selected, isFalse);
    expect(map.markers, isEmpty);
  });

  testWidgets('the back gesture closes the category results route', (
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

    await tester.tap(find.widgetWithText(PlayChip, 'Cafes'));
    await tester.pumpAndSettle();
    expect(container.read(selectedCategoryProvider), 'Cafes');
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.markers, isNotEmpty);

    // The system back gesture pops the results route (not the app) and clears
    // the browse — the same path as `ui.back`.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(container.read(selectedCategoryProvider), isNull);
    expect(map.markers, isEmpty);
    expect(find.text('Search here'), findsOneWidget);
  });

  testWidgets('tapping a category pin opens its place sheet like a list row', (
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

    await tester.tap(find.widgetWithText(PlayChip, 'Cafes'));
    await tester.pumpAndSettle();
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.markers, isNotEmpty);

    // A tap on a drawn result pin — the same signal Mapbox sends — selects the
    // place, keeps the category selected and the other pins, and steps the
    // results route aside so the details sheet shows on the map behind.
    final List<Marker> before = map.markers;
    map.emitMarkerTap(before.first.id);
    await tester.pumpAndSettle();

    expect(container.read(selectedPlaceProvider)?.id, before.first.id);
    expect(container.read(selectedCategoryProvider), 'Cafes');
    expect(container.read(categoryRouteOpenProvider), isFalse);
    expect(map.markers, hasLength(before.length));
    expect(map.markers.where((Marker marker) => marker.selected), hasLength(1));
    expect(find.byType(PlaceDetailsSheet), findsOneWidget);
  });

  testWidgets('closing a chip-browse place sheet returns to the results', (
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

    await tester.tap(find.widgetWithText(PlayChip, 'Cafes'));
    await tester.pumpAndSettle();
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    final int pins = map.markers.length;

    map.emitMarkerTap(map.markers.first.id);
    await tester.pumpAndSettle();
    expect(find.byType(PlaceDetailsSheet), findsOneWidget);

    // Closing the place sheet keeps the browse (chip + pins) and the results
    // sheet comes back.
    await tester.tap(find.byIcon(PlayIcons.close));
    await tester.pumpAndSettle();

    expect(container.read(selectedPlaceProvider), isNull);
    expect(container.read(selectedCategoryProvider), 'Cafes');
    expect(map.markers, hasLength(pins));
    expect(find.byType(PlaceDetailsSheet), findsNothing);
    expect(find.byType(CategoryResultsSheet), findsOneWidget);
  });

  testWidgets('an empty browse names the 250 km search ceiling', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        searchServiceProvider.overrideWithValue(const _EmptySearchService()),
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

    await tester.tap(find.widgetWithText(PlayChip, 'Cafes'));
    await tester.pumpAndSettle();

    expect(find.text('No places found within 250 km'), findsOneWidget);
  });

  testWidgets('a category browse shows shimmering skeletons while loading', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        searchServiceProvider.overrideWithValue(_PendingSearchService()),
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

    await tester.tap(find.widgetWithText(PlayChip, 'Cafes'));
    // The browse future never completes, so pump frames rather than settle —
    // the skeleton shimmer animates forever.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(CategoryResultsSheet), findsOneWidget);
    expect(find.byType(Shimmer), findsWidgets);
    expect(find.byType(ShimmerBox), findsWidgets);
    expect(find.byType(PlaySpinner), findsNothing);
  });

  testWidgets('a pending visit opens the write-review sheet on startup', (
    WidgetTester tester,
  ) async {
    final FakePlaceVisitsRepository visits = FakePlaceVisitsRepository();
    await visits.recordVisit(
      PlaceVisit(
        placeId: 'node/424242',
        name: 'Blue Bottle',
        position: const LatLon(52.52, 13.405),
        category: 'cafe',
        visitedAt: DateTime.utc(2026, 5, 1),
      ),
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        placeVisitsRepositoryProvider.overrideWithValue(visits),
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

    expect(find.byType(WriteReviewSheet), findsOneWidget);
    expect(find.text('Blue Bottle'), findsOneWidget);
    // The visit is consumed, so it will not be offered again.
    expect(await visits.pendingVisits(), isEmpty);
  });
}
