import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/format.dart';
import '../../../domain/entities/lat_lon.dart';
import '../../../domain/entities/place.dart';
import '../../../domain/entities/place_category.dart';
import '../../../domain/entities/recent_search.dart';
import '../../../l10n/l10n.dart';
import '../../../state/commands/commands_provider.dart';
import '../../../state/location.dart';
import '../../../state/saved_places.dart';
import '../../../state/search.dart';
import '../../../state/settings.dart';
import '../../common/entity_labels.dart';
import '../../common/error_text.dart';
import '../../common/highlighted_text.dart';
import '../../common/navigation.dart';
import '../../common/place_result_icon.dart';
import '../../common/result_row_skeleton.dart';
import '../../common/shimmer.dart';
import '../../design/play.dart';

/// Search screen: saved Home/Work and recent searches when empty, debounced
/// results while typing — all in the play style.
///
/// Selecting a result marks it as the selected place and returns to the map,
/// where the details sheet takes over. When a Home/Work slot is being filled
/// ([savedPlacePickProvider]) the selection is saved to that slot instead.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({this.initialQuery, super.key});

  /// A query carried in the URL (`/search?q=…`), seeded into the field and run
  /// once on open so a deep link lands on its results. `null` on a plain open.
  final String? initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    final String? initial = widget.initialQuery;
    if (initial != null) {
      _text.text = initial;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (initial != null) {
        unawaited(
          ref.read(searchControllerProvider.notifier).submitText(initial),
        );
      } else {
        // Always open on the recent list: drop any query/results left by an
        // earlier search so "Recent" (and Home/Work) is what the user sees
        // first.
        ref.read(searchControllerProvider.notifier).reset();
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Submits the query. A query that names a browse category ("cafes",
  /// "coffee", or its localized name) browses it near the map view and returns
  /// to the map, where the results sheet shows the places pinned — a normal text
  /// search stays on this screen. While picking a Home/Work slot a plain search
  /// runs instead.
  void _submit(String value) {
    final bool picking = ref.read(savedPlacePickProvider) != null;
    final PlaceCategory? category = picking
        ? null
        : placeCategoryForSearchLocalized(context.l10n, value);
    if (category != null) {
      unawaited(
        ref
            .read(searchControllerProvider.notifier)
            .submit(value, category: category),
      );
      // Replace the search list with the results route so back lands on the map.
      openCategory(context, replace: true);
      return;
    }
    unawaited(ref.read(searchControllerProvider.notifier).submitText(value));
  }

  /// Selecting a result focuses the map on it (via the same `place.select`
  /// command agents use) and returns to the map, where the details sheet opens.
  /// When a Home/Work slot is being filled, the place is saved there instead.
  Future<void> _select(Place place) async {
    final SavedPlaceSlot? slot = ref.read(savedPlacePickProvider);
    if (slot != null) {
      ref.read(savedPlacePickProvider.notifier).clear();
      await ref.read(commandRegistryProvider).dispatch(
        slot == SavedPlaceSlot.home ? 'place.setHome' : 'place.setWork',
        <String, Object?>{'id': place.id},
      );
      if (mounted) {
        popOrHome(context);
      }
      return;
    }
    await ref.read(commandRegistryProvider).dispatch(
      'place.select',
      <String, Object?>{'id': place.id},
    );
    if (mounted) {
      popOrHome(context);
    }
  }

  /// Starts directions to [place] (the row's ↗ button) and returns to the map.
  Future<void> _directions(Place place) async {
    await ref.read(commandRegistryProvider).dispatch(
      'place.select',
      <String, Object?>{'id': place.id, 'focus': false},
    );
    await ref.read(commandRegistryProvider).dispatch(
      'route.plan',
      <String, Object?>{'id': place.id},
    );
    if (mounted) {
      popOrHome(context);
    }
  }

  /// Starts filling a Home/Work slot: the screen switches to pick mode.
  void _beginPick(SavedPlaceSlot slot) {
    ref.read(savedPlacePickProvider.notifier).begin(slot);
    _text.clear();
    ref.read(searchControllerProvider.notifier).reset();
  }

  /// Removes a saved Home/Work place.
  Future<void> _clearSlot(SavedPlaceSlot slot) async {
    await ref
        .read(commandRegistryProvider)
        .dispatch(
          slot == SavedPlaceSlot.home ? 'place.clearHome' : 'place.clearWork',
          const <String, Object?>{},
        );
  }

  /// Opens a saved Home/Work place (its details sheet) on the map.
  Future<void> _openSaved(Place place) async {
    await ref.read(commandRegistryProvider).dispatch(
      'place.select',
      <String, Object?>{'id': place.id},
    );
    if (mounted) {
      popOrHome(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SearchState state = ref.watch(searchControllerProvider);
    final SavedPlaceSlot? pick = ref.watch(savedPlacePickProvider);
    final String hint = switch (pick) {
      SavedPlaceSlot.home => context.l10n.setHome,
      SavedPlaceSlot.work => context.l10n.setWork,
      null => context.l10n.searchHere,
    };
    return PlayScaffold(
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              PlaySpace.sm,
              PlaySpace.sm,
              PlaySpace.lg,
              PlaySpace.sm,
            ),
            child: Row(
              children: <Widget>[
                PlayIconButton(
                  icon: PlayIcons.back,
                  variant: PlayIconButtonVariant.plain,
                  size: 44,
                  semanticLabel: context.l10n.back,
                  onPressed: () {
                    ref.read(savedPlacePickProvider.notifier).clear();
                    popOrHome(context);
                  },
                ),
                const SizedBox(width: PlaySpace.xs),
                Expanded(
                  child: PlayTextField(
                    controller: _text,
                    hint: hint,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    leading: Icon(
                      PlayIcons.search,
                      size: 20,
                      color: PlayColors.of(context).inkMuted,
                    ),
                    onChanged: ref
                        .read(searchControllerProvider.notifier)
                        .queryChanged,
                    onSubmitted: _submit,
                    trailing: PlayIconButton(
                      icon: PlayIcons.microphone,
                      variant: PlayIconButtonVariant.plain,
                      size: 30,
                      iconSize: 20,
                      semanticLabel: context.l10n.voiceSearch,
                      onPressed: () => context.push('/assistant'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _body(context, state, pick)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, SearchState state, SavedPlaceSlot? pick) {
    switch (state.phase) {
      case SearchPhase.loading:
        // Nothing to keep on screen: show the row skeletons at once. With
        // results already up, hold them until the controller decides the update
        // is taking long enough to warrant a skeleton — and keep the same rows
        // ("Show on map", any category suggestion) so the list does not pop
        // when the refreshed results land.
        if (state.showSkeleton) {
          return _loadingSkeleton();
        }
        return _currentResults(state, pick);
      case SearchPhase.error:
        final ({IconData icon, String text}) presentation = errorPresentation(
          state.error,
          fallback: context.l10n.searchUnavailable,
          l10n: context.l10n,
        );
        return _Message(
          icon: presentation.icon,
          text: presentation.text,
          onRetry: state.query.isEmpty ? null : () => _submit(state.query),
        );
      case SearchPhase.idle:
        return _recentList();
      case SearchPhase.results:
      case SearchPhase.browse:
        if (state.results.isEmpty && _suggestedCategory(state, pick) == null) {
          return _Message(
            icon: PlayIcons.unsupported,
            text: context.l10n.noResults,
          );
        }
        return _currentResults(state, pick);
    }
  }

  Widget _currentResults(SearchState state, SavedPlaceSlot? pick) {
    return _resultsList(
      state.results,
      _suggestedCategory(state, pick),
      // Highlight against the live text the user is typing, not the query the
      // on-screen results came from: the bold follows every keystroke while the
      // (debounced) search itself is still catching up.
      query: state.query,
      showOnMap: state.results.isNotEmpty && pick == null,
    );
  }

  PlaceCategory? _suggestedCategory(SearchState state, SavedPlaceSlot? pick) =>
      pick == null
      ? placeCategoryForSearchLocalized(context.l10n, state.query)
      : null;

  /// Pins the whole result set on the map, like a chip browse.
  Widget _showOnMapRow() {
    return PlayRow(
      leading: _resultLeading(PlayIcons.mapStandard),
      label: context.l10n.showOnMap,
      onTap: () => unawaited(_showOnMap()),
    );
  }

  Widget _resultLeading(IconData icon, {String? caption}) {
    final PlayColors colors = PlayColors.of(context);
    return SizedBox(
      width: 64,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 22, color: colors.ink),
          if (caption != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PlayType.caption.copyWith(color: colors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showOnMap() async {
    await ref
        .read(commandRegistryProvider)
        .dispatch('search.showOnMap', const <String, Object?>{});
    if (mounted) {
      // Replace the search list with the results-on-map route so back lands on
      // the map, exactly like a category chip.
      openCategory(context, replace: true);
    }
  }

  Widget _recentList() {
    final SavedPlaces saved = ref.watch(savedPlacesProvider);
    final List<RecentSearch> recents = ref.watch(recentSearchesProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        PlaySpace.md,
        0,
        PlaySpace.md,
        PlaySpace.xxl,
      ),
      children: <Widget>[
        _SavedPlacesRow(
          saved: saved,
          onAdd: _beginPick,
          onOpen: (Place place) => unawaited(_openSaved(place)),
          onRemove: (SavedPlaceSlot slot) => unawaited(_clearSlot(slot)),
        ),
        const PlayDivider(),
        _RecentHeader(
          onClear: recents.isEmpty
              ? null
              : () => unawaited(
                  ref.read(recentSearchesProvider.notifier).clear(),
                ),
        ),
        if (recents.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              PlaySpace.lg,
              PlaySpace.sm,
              PlaySpace.lg,
              PlaySpace.xl,
            ),
            child: Text(
              context.l10n.noRecentSearches,
              style: PlayType.body.copyWith(
                color: PlayColors.of(context).inkMuted,
              ),
            ),
          )
        else
          for (final RecentSearch entry in recents)
            _RecentTile(
              entry: entry,
              onOpen: _openRecent,
              onDirections: _directions,
              onRemove: (RecentSearch removed) => unawaited(
                ref.read(recentSearchesProvider.notifier).remove(removed),
              ),
            ),
      ],
    );
  }

  void _openRecent(RecentSearch entry) {
    switch (entry) {
      case RecentPlaceSearch(:final Place place):
        unawaited(_select(place));
      case RecentTextSearch(:final String text):
        _text.text = text;
        _submit(text);
    }
  }

  Widget _loadingSkeleton() {
    return Shimmer(
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: PlaySpace.lg),
        itemCount: 6,
        separatorBuilder: (BuildContext context, int index) =>
            const PlayDivider(),
        itemBuilder: (BuildContext context, int index) =>
            const ResultRowSkeleton(),
      ),
    );
  }

  Widget _resultsList(
    List<Place> results,
    PlaceCategory? category, {
    required String query,
    required bool showOnMap,
  }) {
    final LatLon? from = ref.watch(userLocationProvider);
    final bool imperial = ref.watch(imperialUnitsProvider);
    final PlayColors colors = PlayColors.of(context);
    final int mapAction = showOnMap ? 1 : 0;
    final int categorySuggestion = category == null ? 0 : 1;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: PlaySpace.lg),
      itemCount: results.length + mapAction + categorySuggestion,
      separatorBuilder: (BuildContext context, int index) =>
          const PlayDivider(),
      itemBuilder: (BuildContext context, int index) {
        if (showOnMap && index == 0) {
          return _showOnMapRow();
        }
        if (category != null && index == mapAction) {
          return _categoryTile(category, query);
        }
        final Place place = results[index - mapAction - categorySuggestion];
        final String? placeCategory = place.category;
        final String? address = place.address;
        final List<String> detail = <String>[?placeCategory, ?address];
        final String subtitle = detail.join(' · ');
        return PlayRow(
          leading: _resultLeading(
            placeResultIcon(place.category),
            caption: from == null
                ? null
                : formatDistance(
                    place.position.distanceTo(from),
                    imperial: imperial,
                  ),
          ),
          label: place.name,
          labelWidget: HighlightedText(
            text: place.name,
            query: query,
            style: _resultLabelStyle(colors),
            highlightStyle: _resultLabelHighlight(colors),
          ),
          subtitle: detail.isEmpty ? null : subtitle,
          subtitleWidget: detail.isEmpty
              ? null
              : HighlightedText(
                  text: subtitle,
                  query: query,
                  style: _resultSubtitleStyle(colors),
                  highlightStyle: _resultSubtitleHighlight(colors),
                ),
          onTap: () => unawaited(_select(place)),
        );
      },
    );
  }

  /// Result title: the unmatched runs sit at body weight so the matched runs,
  /// drawn in the row's usual strong weight, stand out.
  TextStyle _resultLabelStyle(PlayColors colors) => PlayType.bodyStrong
      .copyWith(color: colors.ink, fontWeight: FontWeight.w500);

  TextStyle _resultLabelHighlight(PlayColors colors) =>
      PlayType.bodyStrong.copyWith(color: colors.ink);

  TextStyle _resultSubtitleStyle(PlayColors colors) =>
      PlayType.caption.copyWith(color: colors.inkMuted);

  TextStyle _resultSubtitleHighlight(PlayColors colors) => PlayType.caption
      .copyWith(color: colors.inkMuted, fontWeight: FontWeight.w900);

  /// The category suggestion shown at the top of the results when the query
  /// names a category chip ("cafes", "coffee", or the localized name): a
  /// coloured magnifying glass and the chip name. Tapping browses that category
  /// nearby — the map stays visible with the places pinned and a results sheet.
  Widget _categoryTile(PlaceCategory category, String query) {
    final PlayColors colors = PlayColors.of(context);
    final String label = placeCategoryLabel(context.l10n, category);
    return PlayRow(
      icon: PlayIcons.search,
      label: label,
      labelWidget: HighlightedText(
        text: label,
        query: query,
        style: _resultLabelStyle(colors),
        highlightStyle: _resultLabelHighlight(colors),
      ),
      onTap: () => unawaited(_browseCategory(category)),
    );
  }

  Future<void> _browseCategory(PlaceCategory category) async {
    await ref.read(commandRegistryProvider).dispatch(
      'search.category',
      <String, Object?>{'name': category.id},
    );
    if (mounted) {
      openCategory(context, replace: true);
    }
  }
}

/// The Home / Work saved row at the top of the empty search list.
class _SavedPlacesRow extends StatelessWidget {
  const _SavedPlacesRow({
    required this.saved,
    required this.onAdd,
    required this.onOpen,
    required this.onRemove,
  });

  final SavedPlaces saved;
  final ValueChanged<SavedPlaceSlot> onAdd;
  final ValueChanged<Place> onOpen;
  final ValueChanged<SavedPlaceSlot> onRemove;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _SavedPlaceCard(
              slot: SavedPlaceSlot.home,
              place: saved.home,
              icon: PlayIcons.home,
              onAdd: onAdd,
              onOpen: onOpen,
              onRemove: onRemove,
            ),
          ),
          ColoredBox(color: colors.line, child: const SizedBox(width: 1)),
          Expanded(
            child: _SavedPlaceCard(
              slot: SavedPlaceSlot.work,
              place: saved.work,
              icon: PlayIcons.work,
              onAdd: onAdd,
              onOpen: onOpen,
              onRemove: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

/// One half of the saved row: a circular icon, the slot label and either an
/// address or "Add", with a menu to remove a set place.
class _SavedPlaceCard extends StatelessWidget {
  const _SavedPlaceCard({
    required this.slot,
    required this.place,
    required this.icon,
    required this.onAdd,
    required this.onOpen,
    required this.onRemove,
  });

  final SavedPlaceSlot slot;
  final Place? place;
  final IconData icon;
  final ValueChanged<SavedPlaceSlot> onAdd;
  final ValueChanged<Place> onOpen;
  final ValueChanged<SavedPlaceSlot> onRemove;

  String _label(AppLocalizations l10n) => switch (slot) {
    SavedPlaceSlot.home => l10n.savedHome,
    SavedPlaceSlot.work => l10n.savedWork,
  };

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final Place? value = place;
    final String label = _label(context.l10n);
    final String subtitle = value == null
        ? context.l10n.add
        : (value.address ?? value.name);
    return PlayPressable(
      onTap: value == null ? () => onAdd(slot) : () => onOpen(value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          PlaySpace.xs,
          PlaySpace.md,
          PlaySpace.xs,
          PlaySpace.md,
        ),
        child: Row(
          children: <Widget>[
            PlaySurface(
              radius: PlayRadii.pill,
              tone: PlayTone.soft,
              shadow: PlayShadow.none,
              padding: const EdgeInsets.all(PlaySpace.md),
              child: Icon(icon, size: 20, color: colors.onPrimarySoft),
            ),
            const SizedBox(width: PlaySpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: PlayType.subtitle.copyWith(color: colors.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PlayType.caption.copyWith(color: colors.inkMuted),
                  ),
                ],
              ),
            ),
            if (value != null)
              PlayMenuButton<String>(
                semanticLabel: context.l10n.removeNamed(label),
                onSelected: (String _) => onRemove(slot),
                items: <PlayMenuItem<String>>[
                  PlayMenuItem<String>(
                    value: 'remove',
                    label: context.l10n.removeNamed(label),
                  ),
                ],
              )
            else
              const SizedBox(width: PlaySpace.sm),
          ],
        ),
      ),
    );
  }
}

/// The "Recent" header with its "Clear recents" pill.
class _RecentHeader extends StatelessWidget {
  const _RecentHeader({required this.onClear});

  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final VoidCallback? clear = onClear;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PlaySpace.xs,
        PlaySpace.sm,
        PlaySpace.xs,
        PlaySpace.sm,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              context.l10n.recent,
              style: PlayType.subtitle.copyWith(color: colors.ink),
            ),
          ),
          PlayButton(
            label: context.l10n.clearRecents,
            variant: PlayButtonVariant.soft,
            size: PlayButtonSize.sm,
            onPressed: clear,
          ),
        ],
      ),
    );
  }
}

/// One recent row: a place (category glyph, name + address) or a text query
/// (clock, the query).
class _RecentTile extends StatelessWidget {
  const _RecentTile({
    required this.entry,
    required this.onOpen,
    required this.onDirections,
    required this.onRemove,
  });

  final RecentSearch entry;
  final ValueChanged<RecentSearch> onOpen;
  final ValueChanged<Place> onDirections;
  final ValueChanged<RecentSearch> onRemove;

  @override
  Widget build(BuildContext context) {
    final (
      IconData icon,
      String title,
      String? subtitle,
      Place? place,
    ) = switch (entry) {
      RecentPlaceSearch(place: final Place value) => (
        placeResultIcon(value.category),
        value.name,
        value.address ?? value.category,
        value,
      ),
      RecentTextSearch(text: final String text) => (
        PlayIcons.recent,
        text,
        null,
        null,
      ),
    };
    final Place? target = place;
    return PlayRow(
      icon: icon,
      label: title,
      subtitle: subtitle,
      onTap: () => onOpen(entry),
      showChevron: false,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PlayIconButton(
            icon: PlayIcons.goTo,
            variant: PlayIconButtonVariant.plain,
            size: 40,
            iconSize: 18,
            semanticLabel: target == null
                ? context.l10n.search
                : context.l10n.directions,
            onPressed: () =>
                target == null ? onOpen(entry) : onDirections(target),
          ),
          PlayMenuButton<String>(
            semanticLabel: context.l10n.more,
            onSelected: (String _) => onRemove(entry),
            items: <PlayMenuItem<String>>[
              PlayMenuItem<String>(
                value: 'remove',
                label: context.l10n.removeFromRecent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final VoidCallback? retry = onRetry;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 44, color: colors.inkFaint),
          const SizedBox(height: PlaySpace.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PlaySpace.xl),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: PlayType.body.copyWith(color: colors.inkMuted),
            ),
          ),
          if (retry != null) ...<Widget>[
            const SizedBox(height: PlaySpace.lg),
            PlayButton(
              label: context.l10n.retry,
              icon: PlayIcons.refresh,
              variant: PlayButtonVariant.ghost,
              onPressed: retry,
            ),
          ],
        ],
      ),
    );
  }
}
