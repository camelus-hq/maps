import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/format.dart';
import '../../../domain/entities/lat_lon.dart';
import '../../../domain/entities/place.dart';
import '../../../domain/usecases/browse_category.dart';
import '../../../state/commands/commands_provider.dart';
import '../../../state/home.dart';
import '../../../state/search.dart';
import '../../../state/settings.dart';
import '../../common/error_text.dart';
import '../../common/map_sheet.dart';
import '../../common/navigation.dart';
import '../../common/place_result_icon.dart';
import '../../common/shimmer.dart';
import '../../design/play.dart';

/// The draggable results sheet shown while browsing a category: the map stays
/// visible behind it with the nearby places highlighted, in the play style.
class CategoryResultsSheet extends ConsumerWidget {
  const CategoryResultsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayColors colors = PlayColors.of(context);
    final String? category = ref.watch(selectedCategoryProvider);
    final SearchState search = ref.watch(searchControllerProvider);
    // A chip browse is titled by its category; a text search shown on the map
    // ("Show on map") by its query.
    final String title = category ?? search.query.trim();
    return MapSheet(
      initialChildSize: 0.45,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      snap: true,
      snapSizes: const <double>[0.45, 0.9],
      builder: (BuildContext context, ScrollController scrollController) {
        return PlaySheet(
          child: Column(
            children: <Widget>[
              const PlaySheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  PlaySpace.lg,
                  0,
                  PlaySpace.sm,
                  PlaySpace.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title.isEmpty ? 'Nearby' : title,
                        style: PlayType.title.copyWith(color: colors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    PlayIconButton(
                      icon: PlayIcons.close,
                      variant: PlayIconButtonVariant.plain,
                      size: 44,
                      semanticLabel: 'Close',
                      onPressed: () => unawaited(_close(ref, context)),
                    ),
                  ],
                ),
              ),
              Expanded(child: _body(context, ref, search, scrollController)),
            ],
          ),
        );
      },
    );
  }

  /// Clears the browse and, when it is showing as a pushed route, pops it.
  Future<void> _close(WidgetRef ref, BuildContext context) async {
    await ref
        .read(commandRegistryProvider)
        .dispatch('search.category', const <String, Object?>{});
    if (context.mounted) {
      popOrHome(context);
    }
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    SearchState search,
    ScrollController scrollController,
  ) {
    final PlayColors colors = PlayColors.of(context);
    switch (search.status) {
      case SearchStatus.loading:
        return _loading(scrollController);
      case SearchStatus.error:
        final ({IconData icon, String text}) presentation = errorPresentation(
          search.error,
          fallback: 'Could not load places',
        );
        return _message(
          scrollController,
          Padding(
            padding: const EdgeInsets.all(PlaySpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(presentation.icon, size: 34, color: colors.inkFaint),
                const SizedBox(height: PlaySpace.md),
                Text(
                  presentation.text,
                  textAlign: TextAlign.center,
                  style: PlayType.body.copyWith(color: colors.inkMuted),
                ),
              ],
            ),
          ),
        );
      case SearchStatus.idle:
        return _message(scrollController, const SizedBox.shrink());
      case SearchStatus.data:
        if (search.results.isEmpty) {
          return _message(
            scrollController,
            Padding(
              padding: const EdgeInsets.all(PlaySpace.lg),
              child: Text(
                _emptyMessage(ref),
                textAlign: TextAlign.center,
                style: PlayType.body.copyWith(color: colors.inkMuted),
              ),
            ),
          );
        }
        return _results(ref, search.results, scrollController);
    }
  }

  /// The empty-state copy: the browse widens its search up to
  /// [BrowseCategory.maxRadiusMeters] before giving up, so name that ceiling
  /// rather than claiming nothing is "nearby".
  String _emptyMessage(WidgetRef ref) {
    final bool imperial = ref.watch(imperialUnitsProvider);
    final String limit = imperial
        ? '${(BrowseCategory.maxRadiusMeters / 1609.344).round()} mi'
        : '${(BrowseCategory.maxRadiusMeters / 1000).round()} km';
    return 'No places found within $limit';
  }

  /// A centred [child] that still drives [scrollController].
  ///
  /// [MapSheet] can only measure the sheet — and so attach the floating chrome
  /// — once its scroll controller is attached, which only happens when the
  /// builder hands it to a scrollable. The loading/error/empty states are not
  /// lists, so without this the chrome would stay anchored to the previous
  /// sheet until the results appeared.
  Widget _message(ScrollController scrollController, Widget child) {
    return CustomScrollView(
      controller: scrollController,
      slivers: <Widget>[
        SliverFillRemaining(hasScrollBody: false, child: Center(child: child)),
      ],
    );
  }

  /// The loading state: row-shaped skeletons that shimmer in place of the
  /// results list, so the sheet keeps its shape while the browse is in flight.
  Widget _loading(ScrollController scrollController) {
    return Shimmer(
      child: ListView.separated(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(horizontal: PlaySpace.lg),
        itemCount: 6,
        separatorBuilder: (BuildContext context, int index) =>
            const PlayDivider(),
        itemBuilder: (BuildContext context, int index) =>
            const _ResultRowSkeleton(),
      ),
    );
  }

  Widget _results(
    WidgetRef ref,
    List<Place> places,
    ScrollController scrollController,
  ) {
    final LatLon? from = ref.watch(userLocationProvider).value;
    final bool imperial = ref.watch(imperialUnitsProvider);
    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: PlaySpace.lg),
      itemCount: places.length,
      separatorBuilder: (BuildContext context, int index) =>
          const PlayDivider(),
      itemBuilder: (BuildContext context, int index) {
        final Place place = places[index];
        final List<String> detail = <String>[?place.category, ?place.address];
        return PlayRow(
          icon: placeResultIcon(place.category),
          iconCaption: from == null
              ? null
              : formatDistance(
                  place.position.distanceTo(from),
                  imperial: imperial,
                ),
          label: place.name,
          subtitle: detail.isEmpty ? null : detail.join(' · '),
          onTap: () => unawaited(
            // `place.select` opens the place sheet and drops the category
            // highlight; the results route steps aside (see
            // `CategoryResultsScreen`) exactly as it does when a map pin is
            // tapped.
            ref.read(commandRegistryProvider).dispatch(
              'place.select',
              <String, Object?>{'id': place.id},
            ),
          ),
        );
      },
    );
  }
}

/// One row of the loading skeleton, matching a [PlayRow]: a round icon slot, a
/// title line, an optional subtitle line and the trailing chevron.
class _ResultRowSkeleton extends StatelessWidget {
  const _ResultRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: PlaySpace.xs,
        vertical: PlaySpace.md,
      ),
      child: Row(
        children: <Widget>[
          ShimmerBox(height: 22, circle: true),
          SizedBox(width: PlaySpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ShimmerBox(width: 160, height: 14),
                SizedBox(height: PlaySpace.sm),
                ShimmerBox(width: 90, height: 12),
              ],
            ),
          ),
          SizedBox(width: PlaySpace.sm),
          ShimmerBox(width: 16, height: 16, radius: PlayRadii.xs),
        ],
      ),
    );
  }
}
