import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/place.dart';
import '../../../l10n/l10n.dart';
import '../../../state/commands/commands_provider.dart';
import '../../../state/home.dart';
import '../../../state/place.dart';
import '../../common/map_sheet.dart';
import '../../design/play.dart';
import '../../social/widgets/live_share_card.dart';

/// The draggable map-home sheet. Its content follows the active bottom-nav tab
/// (Explore / You / Contribute), on the play sheet surface.
class HomeFeedSheet extends ConsumerWidget {
  const HomeFeedSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeTab tab = ref.watch(homeTabProvider);
    return MapSheet(
      initialChildSize: 0.16,
      minChildSize: 0.16,
      maxChildSize: 0.92,
      snap: true,
      snapSizes: const <double>[0.16, 0.42, 0.92],
      builder: (BuildContext context, ScrollController scrollController) {
        return PlaySheet(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              PlaySpace.lg,
              0,
              PlaySpace.lg,
              PlaySpace.lg,
            ),
            children: <Widget>[
              // First child of the scroll view, so it also drags the sheet.
              const PlaySheetHandle(),
              const SizedBox(height: PlaySpace.sm),
              ..._content(context, ref, tab),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, HomeTab tab) =>
      switch (tab) {
        HomeTab.explore => _explore(context),
        HomeTab.you => _you(context, ref),
        HomeTab.contribute => _contribute(context),
      };

  List<Widget> _explore(BuildContext context) => <Widget>[
    _heading(context, context.l10n.tabExplore),
    const SizedBox(height: PlaySpace.sm),
    const LiveShareCard(),
    PlayRow(icon: PlayIcons.nearby, label: context.l10n.nearby),
    PlayRow(
      icon: PlayIcons.friends,
      label: context.l10n.friends,
      onTap: () => context.push('/friends'),
    ),
    PlayRow(
      icon: PlayIcons.recent,
      label: context.l10n.recent,
      onTap: () => context.push('/search'),
    ),
    PlayRow(
      icon: PlayIcons.route,
      label: context.l10n.recentTrips,
      onTap: () => context.push('/trips'),
    ),
    PlayRow(
      icon: PlayIcons.saved,
      label: context.l10n.savedPlacesTitle,
      onTap: () => context.push('/saved'),
    ),
  ];

  List<Widget> _you(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Place>> saved = ref.watch(bookmarksProvider);
    return <Widget>[
      _heading(context, context.l10n.savedPlaces),
      const SizedBox(height: PlaySpace.sm),
      ...saved.when(
        loading: () => <Widget>[
          PlayRow(
            icon: PlayIcons.loading,
            label: context.l10n.loadingSavedPlaces,
          ),
        ],
        error: (Object error, StackTrace stack) => <Widget>[
          PlayRow(
            icon: PlayIcons.error,
            label: context.l10n.couldNotLoadSavedPlaces,
          ),
        ],
        data: (List<Place> places) => places.isEmpty
            ? <Widget>[
                PlayRow(
                  icon: PlayIcons.saved,
                  label: context.l10n.noSavedPlaces,
                ),
              ]
            : <Widget>[
                for (final Place place in places)
                  PlayRow(
                    icon: PlayIcons.savedFilled,
                    label: place.name,
                    subtitle: place.address,
                    onTap: () => unawaited(
                      ref.read(commandRegistryProvider).dispatch(
                        'place.select',
                        <String, Object?>{'id': place.id},
                      ),
                    ),
                  ),
              ],
      ),
    ];
  }

  List<Widget> _contribute(BuildContext context) => <Widget>[
    _heading(context, context.l10n.tabContribute),
    const SizedBox(height: PlaySpace.sm),
    PlayRow(
      icon: PlayIcons.contributePlace,
      label: context.l10n.contributionsUnavailable,
      subtitle: context.l10n.contributionsSubtitle,
      enabled: false,
    ),
  ];

  Widget _heading(BuildContext context, String text) => Text(
    text,
    style: PlayType.headline.copyWith(color: PlayColors.of(context).ink),
  );
}
