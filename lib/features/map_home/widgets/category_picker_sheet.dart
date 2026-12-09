import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/place_category.dart';
import '../../../l10n/l10n.dart';
import '../../../state/commands/commands_provider.dart';
import '../../../state/settings.dart';
import '../../common/entity_labels.dart';
import '../../common/navigation.dart';
import '../../common/place_result_icon.dart';
import '../../design/play.dart';

/// Presents the category picker as a play modal sheet: every browse category,
/// grouped, with the pinned ones highlighted.
Future<void> showCategoryPicker(BuildContext context) async {
  await showPlaySheet<void>(
    context,
    heightFactor: 0.85,
    builder: (BuildContext context) => const CategoryPickerSheet(),
  );
}

/// A scrollable grid of browse-category chips grouped like the OpenStreetMap
/// wiki's `Key:amenity` sections.
///
/// * **Short press** runs the category browse (opens the search screen).
/// * **Long press** pins the category to the chip row under the search bar (or
///   unpins it), up to [maxPinnedCategories].
class CategoryPickerSheet extends ConsumerWidget {
  const CategoryPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayColors colors = PlayColors.of(context);
    final List<String> pinned = ref.watch(settingsProvider).pinnedCategoryIds;
    final Set<String> pinnedSet = pinned.toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            PlaySpace.lg,
            0,
            PlaySpace.lg,
            PlaySpace.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.l10n.chooseCategories,
                style: PlayType.title.copyWith(color: colors.ink),
              ),
              const SizedBox(height: PlaySpace.xs),
              Text(
                context.l10n.tapToSearchNearbyHint(
                  pinned.length,
                  maxPinnedCategories,
                ),
                style: PlayType.caption.copyWith(color: colors.inkMuted),
              ),
            ],
          ),
        ),
        const PlayDivider(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: PlaySpace.lg,
              vertical: PlaySpace.sm,
            ),
            children: <Widget>[
              for (final String group in categoryGroups)
                _group(context, ref, group, pinnedSet),
            ],
          ),
        ),
      ],
    );
  }

  Widget _group(
    BuildContext context,
    WidgetRef ref,
    String group,
    Set<String> pinned,
  ) {
    final List<PlaceCategory> categories = <PlaceCategory>[
      for (final PlaceCategory category in placeCategories)
        if (category.group == group) category,
    ];
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(
            top: PlaySpace.sm,
            bottom: PlaySpace.sm,
          ),
          child: Text(
            categoryGroupLabel(context.l10n, group).toUpperCase(),
            style: PlayType.overline.copyWith(
              color: PlayColors.of(context).inkMuted,
            ),
          ),
        ),
        Wrap(
          spacing: PlaySpace.sm,
          runSpacing: PlaySpace.sm,
          children: <Widget>[
            for (final PlaceCategory category in categories)
              _chip(context, ref, category, pinned.contains(category.id)),
          ],
        ),
        const SizedBox(height: PlaySpace.md),
      ],
    );
  }

  Widget _chip(
    BuildContext context,
    WidgetRef ref,
    PlaceCategory category,
    bool pinned,
  ) {
    return PlayChip(
      label: placeCategoryLabel(context.l10n, category),
      icon: placeResultIcon(category.id),
      selected: pinned,
      onTap: () => _search(context, ref, category),
      onLongPress: () => unawaited(_togglePin(context, ref, category)),
    );
  }

  Future<void> _togglePin(
    BuildContext context,
    WidgetRef ref,
    PlaceCategory category,
  ) async {
    final PinResult result = await ref
        .read(settingsProvider.notifier)
        .togglePinnedCategory(category.id);
    if (!context.mounted) {
      return;
    }
    final String? message = switch (result) {
      PinResult.limitReached => context.l10n.pinLimitReached(
        maxPinnedCategories,
      ),
      PinResult.pinned => context.l10n.categoryPinned(
        placeCategoryLabel(context.l10n, category),
      ),
      PinResult.unpinned => context.l10n.categoryUnpinned(
        placeCategoryLabel(context.l10n, category),
      ),
      PinResult.unchanged => null,
    };
    if (message != null) {
      showPlayToast(context, message);
    }
  }

  /// Short press: browse the category (the chip-row behaviour) and open the
  /// results over the map. Closes the picker first so it does not sit under the
  /// results route.
  void _search(BuildContext context, WidgetRef ref, PlaceCategory category) {
    final registry = ref.read(commandRegistryProvider);
    Navigator.of(context).maybePop();
    unawaited(
      registry.dispatch('search.category', <String, Object?>{
        'name': category.id,
      }),
    );
    openCategory(context);
  }
}
