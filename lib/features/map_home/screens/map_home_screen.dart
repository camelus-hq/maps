import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../domain/entities/place.dart';
import '../../../state/config.dart';
import '../../../state/home.dart';
import '../../../state/map_startup.dart';
import '../../../state/map_taps.dart';
import '../../../state/navigation.dart';
import '../../../state/place.dart';
import '../../../state/place_visits.dart';
import '../../../state/reviews.dart';
import '../../../state/route.dart';
import '../../../state/search.dart';
import '../../../state/settings.dart';
import '../../../state/social.dart';
import '../../../state/transit_departures.dart';
import '../../design/play.dart';
import '../../directions/screens/directions_sheet.dart';
import '../../directions/widgets/directions_endpoint_card.dart';
import '../../directions/widgets/transit/transit_departures_sheet.dart';
import '../../navigation/widgets/navigation_notification_layer.dart';
import '../../navigation/widgets/navigation_overlay.dart';
import '../../onboarding/screens/onboarding_screen.dart';
import '../../place_details/widgets/place_details_sheet.dart';
import '../../push/push_notification_layer.dart';
import '../../reviews/widgets/write_review_sheet.dart';
import '../../social/screens/friend_location_sheet.dart';
import '../widgets/category_chips.dart';
import '../widgets/category_results_sheet.dart';
import '../widgets/friend_review_chip.dart';
import '../widgets/home_shell.dart';
import '../widgets/map_attribution.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_surface.dart';
import '../widgets/map_viewport_layer.dart';
import '../widgets/review_map_layer.dart';
import '../widgets/search_area_chip.dart';
import '../widgets/search_bar_pill.dart';

/// The persistent map-home shell: map surface, search bar, category chips and a
/// bottom sheet — replaced by the place/directions sheet or active guidance.
class MapHomeScreen extends ConsumerWidget {
  const MapHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // First run: show the onboarding (terms, then the location rationale)
    // before the map. Until the persisted flag has loaded we keep a neutral
    // canvas rather than the map: building the map here would spin up the
    // location controls and ask the OS for permission before the user has made
    // any choice (the `false` default of the previous gate let the map — and so
    // the prompt — flash on every launch).
    final AsyncValue<bool> onboardingSeen = ref.watch(onboardingSeenProvider);
    if (onboardingSeen.value != true) {
      return onboardingSeen.hasValue
          ? const OnboardingScreen()
          : const _StartupCanvas();
    }
    // Chooses the opening camera once: lock on the device when we can be
    // located, otherwise fall back to the country view (Germany). Invisible.
    ref.watch(mapStartupProvider);
    // Offers a review for a place the user navigated to before this launch.
    // Invisible; it opens the composer itself once the map is calm.
    ref.watch(reviewReminderProvider);
    final Place? selected = ref.watch(selectedPlaceProvider);
    final RouteState routeState = ref.watch(routeControllerProvider);
    // Results pinned on the map as a selectable set: a category browse (its
    // chip is set immediately, so the sheet shows while it loads) or the search
    // screen's "Show on map".
    final String? category = ref.watch(selectedCategoryProvider);
    final bool resultsOnMap =
        category != null ||
        ref.watch(
          searchControllerProvider.select(
            (SearchState state) => state.phase == SearchPhase.browse,
          ),
        );
    // While the pushed results route is open, that route owns the sheet.
    final bool categoryRouteOpen = ref.watch(categoryRouteOpenProvider);
    final String? friend = ref.watch(selectedFriendProvider);
    final ReviewComposerState composer = ref.watch(reviewComposerProvider);
    final bool composing = composer.isOpen;
    final NavState nav = ref.watch(navigationControllerProvider);
    final bool navigating = nav.status != NavStatus.idle;
    // Keeps the saved-place star markers in sync while the map is shown.
    ref.watch(savedMarkersProvider);
    // Keeps the live friend badges in sync while the map is shown.
    ref.watch(friendMarkersProvider);
    // Routes map taps (result markers + native POIs) into the place flow.
    ref.watch(mapTapProvider);

    final PlayColors colors = PlayColors.of(context);
    // A full-bleed, Material-free host: the map (a platform view) fills the
    // screen, so the map must not be inset by a safe area and must not shrink
    // when the soft keyboard opens — a text field pushed on top of this route
    // (e.g. search) lifts itself above the keyboard instead.
    return ColoredBox(
      color: colors.canvas,
      child: DefaultTextStyle(
        style: PlayType.body.copyWith(color: colors.ink),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const MapSurface(),
            // Measures the map viewport (used to bound POI searches to what is
            // on screen). Invisible.
            const MapViewportLayer(),
            // Measures the viewport and keeps the review badges in sync with the
            // camera (queries only what is on screen). Invisible.
            const ReviewMapLayer(),

            if (!navigating) ...<Widget>[
              if (!composing)
                SafeArea(
                  bottom: false,
                  child: routeState.status != RouteStatus.idle
                      // Directions: the search bar is replaced by the
                      // start/stop/destination card that overhangs the map. It is
                      // top-aligned so the transparent Stack region below it still
                      // passes map gestures through.
                      ? Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.sm,
                              AppSpacing.md,
                              0,
                            ),
                            child: const DirectionsEndpointCard(),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.sm,
                                AppSpacing.md,
                                0,
                              ),
                              child: SearchBarPill(
                                onTap: () => context.push('/search'),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const CategoryChips(),
                            const SizedBox(height: AppSpacing.xs),
                            const FriendReviewChip(),
                            const SearchAreaChip(),
                          ],
                        ),
                ),
              // The sheet is measured by [MapSheet] (each sheet wraps its
              // `DraggableScrollableSheet` in it) so the floating chrome below can
              // attach to its top edge. Transition with a fade only — a slide
              // would translate the sheet's measured region while it animates, and
              // the chrome would briefly (and, after settling, incorrectly) anchor
              // to the offset position.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: categoryRouteOpen
                    // The results route is showing the sheet; the map home holds
                    // nothing so exactly one sheet reports the chrome anchor and
                    // the chrome re-anchors when the route pops.
                    ? const SizedBox.shrink()
                    : _sheet(
                        composing,
                        selected,
                        routeState,
                        resultsOnMap,
                        friend,
                      ),
              ),
              if (!(routeState.isTransit && routeState.transitDetailOpen))
                const MapControls(),
              if (ref.watch(appConfigProvider).hasMapboxToken)
                const MapAttribution(),
            ],
            if (navigating) const NavigationOverlay(),
            // The "Departures" board floats above whatever sheet is showing (the
            // journey detail or the live navigation sheet) when a station on the
            // timeline is tapped.
            if (ref.watch(transitDeparturesProvider).isOpen)
              const TransitDeparturesSheet(),
            // Drives the ongoing OS notification of the running trip (and routes
            // its "Exit navigation" action back into guidance). Invisible.
            const NavigationNotificationLayer(),
            // Keeps the push registration alive and turns foreground DMs into
            // notifications. Invisible.
            const PushNotificationLayer(),
          ],
        ),
      ),
    );
  }

  /// The active bottom sheet: review composer > directions > place > friend >
  /// results-on-map > home.
  Widget _sheet(
    bool composing,
    Place? selected,
    RouteState routeState,
    bool resultsOnMap,
    String? friend,
  ) {
    if (composing) {
      return const WriteReviewSheet(key: ValueKey<String>('write-review'));
    }
    if (routeState.status != RouteStatus.idle) {
      return const DirectionsSheet(key: ValueKey<String>('directions'));
    }
    if (selected != null) {
      return PlaceDetailsSheet(
        key: ValueKey<String>('place-${selected.id}'),
        place: selected,
      );
    }
    if (friend != null) {
      return FriendLocationSheet(
        key: ValueKey<String>('friend-$friend'),
        pubkey: friend,
      );
    }
    if (resultsOnMap) {
      return const CategoryResultsSheet(key: ValueKey<String>('results'));
    }
    return const HomeShell(key: ValueKey<String>('home'));
  }
}

/// A neutral first frame, shown while the persisted onboarding flag loads.
///
/// It deliberately builds nothing that touches the map or the device location,
/// so the OS permission prompt can only appear after the user has chosen to
/// allow location.
class _StartupCanvas extends StatelessWidget {
  const _StartupCanvas();

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return ColoredBox(
      color: colors.canvas,
      child: Center(
        child: Icon(PlayIcons.brand, size: 56, color: colors.primary),
      ),
    );
  }
}
