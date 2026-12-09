import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../domain/entities/transit.dart';
import '../../../../l10n/l10n.dart';
import '../../../../state/route.dart';
import '../../../common/entity_labels.dart';
import '../../../common/error_text.dart';
import '../../../common/shimmer.dart';
import '../../../design/play.dart';
import 'transit_common.dart';
import 'transit_itinerary_card.dart';

/// Step 1 of the transit flow: when to leave, what to prefer, and the list of
/// journeys. Tapping a journey opens its detail (step 2).
class TransitSection extends ConsumerWidget {
  const TransitSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RouteState state = ref.watch(routeControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _TimeChips(state: state),
        const SizedBox(height: AppSpacing.sm),
        _PreferRow(state: state),
        const SizedBox(height: AppSpacing.sm),
        _RoutePreferenceRow(state: state),
        const SizedBox(height: AppSpacing.md),
        _TransitBody(state: state),
      ],
    );
  }
}

/// "Leave now / Depart at / Arrive by". Choosing a departure or arrival opens a
/// date-then-time picker; the chosen time is shown and can be changed.
class _TimeChips extends ConsumerWidget {
  const _TimeChips({required this.state});

  final RouteState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RouteController controller = ref.read(
      routeControllerProvider.notifier,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: PlayChip(
                  label: context.l10n.transitLeaveNow,
                  selected: state.transitTimeMode == TransitTimeMode.leaveNow,
                  onTap: () => unawaited(
                    controller.setTransitTimeOfDay(
                      TransitTimeMode.leaveNow,
                      null,
                    ),
                  ),
                ),
              ),
              for (final (TransitTimeMode mode, String label)
                  in <(TransitTimeMode, String)>[
                    (TransitTimeMode.departAt, context.l10n.transitDepartAt),
                    (TransitTimeMode.arriveBy, context.l10n.transitArriveBy),
                  ])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: PlayChip(
                    label: label,
                    selected: state.transitTimeMode == mode,
                    onTap: () => unawaited(
                      _pickDateTime(context, ref, controller, mode),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (state.transitTimeMode != TransitTimeMode.leaveNow)
          Align(
            alignment: Alignment.centerLeft,
            child: PlayButton(
              label: transitClock(
                context,
                (state.transitTime ?? DateTime.now()).toLocal(),
              ),
              icon: PlayIcons.clock,
              variant: PlayButtonVariant.ghost,
              size: PlayButtonSize.sm,
              onPressed: () => unawaited(
                _pickDateTime(context, ref, controller, state.transitTimeMode),
              ),
            ),
          ),
      ],
    );
  }

  /// Opens the date-and-time picker and re-plans with the result.
  Future<void> _pickDateTime(
    BuildContext context,
    WidgetRef ref,
    RouteController controller,
    TransitTimeMode mode,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime initial =
        state.transitTime ?? now.add(const Duration(minutes: 5));
    final DateTime? picked = await showPlaySheet<DateTime>(
      context,
      builder: (BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          PlaySpace.lg,
          0,
          PlaySpace.lg,
          PlaySpace.lg,
        ),
        child: _PlayDateTimePicker(initial: initial),
      ),
    );
    if (picked == null) {
      return;
    }
    await controller.setTransitTimeOfDay(mode, picked);
  }
}

/// A play date-and-time picker: a month grid over hour/minute steppers. It
/// replaces the Material `showDatePicker`/`showTimePicker` pair (the play kit
/// has no pickers of its own yet).
class _PlayDateTimePicker extends StatefulWidget {
  const _PlayDateTimePicker({required this.initial});

  final DateTime initial;

  @override
  State<_PlayDateTimePicker> createState() => _PlayDateTimePickerState();
}

class _PlayDateTimePickerState extends State<_PlayDateTimePicker> {
  late DateTime _value = widget.initial;
  late int _year = widget.initial.year;
  late int _month = widget.initial.month;

  void _shiftMonth(int delta) {
    final int index = _year * 12 + (_month - 1) + delta;
    setState(() {
      _year = index ~/ 12;
      _month = index % 12 + 1;
    });
  }

  void _shiftMinutes(int delta) {
    setState(() => _value = _value.add(Duration(minutes: delta)));
  }

  void _selectDay(int day) {
    setState(
      () => _value = DateTime(_year, _month, day, _value.hour, _value.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final List<String> months = <String>[
      context.l10n.transitMonthJanuary,
      context.l10n.transitMonthFebruary,
      context.l10n.transitMonthMarch,
      context.l10n.transitMonthApril,
      context.l10n.transitMonthMay,
      context.l10n.transitMonthJune,
      context.l10n.transitMonthJuly,
      context.l10n.transitMonthAugust,
      context.l10n.transitMonthSeptember,
      context.l10n.transitMonthOctober,
      context.l10n.transitMonthNovember,
      context.l10n.transitMonthDecember,
    ];
    final List<String> weekdays = <String>[
      context.l10n.transitWeekdayMon,
      context.l10n.transitWeekdayTue,
      context.l10n.transitWeekdayWed,
      context.l10n.transitWeekdayThu,
      context.l10n.transitWeekdayFri,
      context.l10n.transitWeekdaySat,
      context.l10n.transitWeekdaySun,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          context.l10n.transitChooseTime,
          style: PlayType.title.copyWith(color: colors.ink),
        ),
        const SizedBox(height: PlaySpace.md),
        Row(
          children: <Widget>[
            PlayIconButton(
              icon: PlayIcons.back,
              variant: PlayIconButtonVariant.plain,
              size: 36,
              semanticLabel: context.l10n.transitPreviousMonth,
              onPressed: () => _shiftMonth(-1),
            ),
            Expanded(
              child: Text(
                '${months[_month - 1]} $_year',
                textAlign: TextAlign.center,
                style: PlayType.bodyStrong.copyWith(color: colors.ink),
              ),
            ),
            PlayIconButton(
              icon: PlayIcons.next,
              variant: PlayIconButtonVariant.plain,
              size: 36,
              semanticLabel: context.l10n.transitNextMonth,
              onPressed: () => _shiftMonth(1),
            ),
          ],
        ),
        const SizedBox(height: PlaySpace.xs),
        Row(
          children: <Widget>[
            for (final String weekday in weekdays)
              Expanded(
                child: Text(
                  weekday,
                  textAlign: TextAlign.center,
                  style: PlayType.caption.copyWith(color: colors.inkMuted),
                ),
              ),
          ],
        ),
        const SizedBox(height: PlaySpace.xs),
        ..._weeks(colors),
        const SizedBox(height: PlaySpace.md),
        _TimeRow(
          title: context.l10n.transitTime,
          earlierSemanticLabel: context.l10n.transitEarlier,
          laterSemanticLabel: context.l10n.transitLater,
          label: formatClockLabel(
            _value,
            use24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          ),
          onEarlier: () => _shiftMinutes(-15),
          onLater: () => _shiftMinutes(15),
        ),
        const SizedBox(height: PlaySpace.lg),
        Row(
          children: <Widget>[
            Expanded(
              child: PlayButton(
                label: context.l10n.cancel,
                variant: PlayButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: PlaySpace.sm),
            Expanded(
              child: PlayButton(
                label: context.l10n.transitSet,
                onPressed: () => Navigator.of(context).pop(_value),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _weeks(PlayColors colors) {
    final DateTime first = DateTime(_year, _month, 1);
    final int daysInMonth = DateTime(_year, _month + 1, 0).day;
    final int leading = first.weekday - 1;
    final List<int> cells = <int>[
      for (int i = 0; i < leading; i++) 0,
      for (int day = 1; day <= daysInMonth; day++) day,
    ];
    while (cells.length % 7 != 0) {
      cells.add(0);
    }
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < cells.length; start += 7) {
      rows.add(
        Row(
          children: <Widget>[
            for (int i = start; i < start + 7; i++)
              Expanded(child: _dayCell(cells[i], colors)),
          ],
        ),
      );
    }
    return rows;
  }

  Widget _dayCell(int day, PlayColors colors) {
    if (day == 0) {
      return const SizedBox(height: 40);
    }
    final bool selected =
        _value.year == _year && _value.month == _month && _value.day == day;
    return PlayPressable(
      onTap: () => _selectDay(day),
      scale: 0.9,
      child: SizedBox(
        height: 40,
        child: Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: selected ? colors.primary : const Color(0x00000000),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$day',
                style: PlayType.caption.copyWith(
                  color: selected ? colors.onPrimary : colors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The stepper row shared by the date/time picker and the max-bike-time sheet.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.onEarlier,
    required this.onLater,
    required this.title,
    required this.earlierSemanticLabel,
    required this.laterSemanticLabel,
  });

  /// The centre value shown between the steppers.
  final String label;

  /// The left-hand label naming what is being stepped.
  final String title;

  final String earlierSemanticLabel;
  final String laterSemanticLabel;
  final VoidCallback onEarlier;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(title, style: PlayType.body.copyWith(color: colors.ink)),
        ),
        PlayIconButton(
          icon: PhosphorIconsRegular.minus,
          variant: PlayIconButtonVariant.surface,
          tone: PlayTone.soft,
          size: 36,
          iconSize: 16,
          semanticLabel: earlierSemanticLabel,
          onPressed: onEarlier,
        ),
        SizedBox(
          width: 84,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: PlayType.bodyStrong.copyWith(color: colors.ink),
          ),
        ),
        PlayIconButton(
          icon: PlayIcons.add,
          variant: PlayIconButtonVariant.surface,
          tone: PlayTone.soft,
          size: 36,
          iconSize: 16,
          semanticLabel: laterSemanticLabel,
          onPressed: onLater,
        ),
      ],
    );
  }
}

/// The "Prefer Bus / Subway / Train / Tram" filter chips.
class _PreferRow extends ConsumerWidget {
  const _PreferRow({required this.state});

  final RouteState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _LabelledChips(
      label: context.l10n.transitPrefer,
      children: <Widget>[
        for (final TransitModeGroup group in const <TransitModeGroup>[
          TransitModeGroup.bus,
          TransitModeGroup.subway,
          TransitModeGroup.train,
          TransitModeGroup.tram,
        ])
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: PlayChip(
              icon: transitModeIcon(group.modes.first),
              label: transitModeGroupLabel(context.l10n, group),
              selected: group.modes.every(state.transitModes.contains),
              onTap: () => unawaited(
                ref
                    .read(routeControllerProvider.notifier)
                    .toggleTransitGroup(group),
              ),
            ),
          ),
      ],
    );
  }
}

/// The "Fewer transfers / Less walking" ranking chips.
class _RoutePreferenceRow extends ConsumerWidget {
  const _RoutePreferenceRow({required this.state});

  final RouteState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RouteController controller = ref.read(
      routeControllerProvider.notifier,
    );
    return _LabelledChips(
      label: context.l10n.transitRoute,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: PlayChip(
            label: context.l10n.transitFewerTransfers,
            selected: state.fewerTransfers,
            onTap: () =>
                unawaited(controller.setFewerTransfers(!state.fewerTransfers)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: PlayChip(
            label: context.l10n.transitLessWalking,
            selected: state.lessWalking,
            onTap: () =>
                unawaited(controller.setLessWalking(!state.lessWalking)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: PlayChip(
            label: context.l10n.transitBikeToStop,
            selected: state.transitPreMode == TransitAccessMode.bike,
            onTap: () => unawaited(
              controller.setTransitAccessModes(
                pre: state.transitPreMode == TransitAccessMode.bike
                    ? TransitAccessMode.walk
                    : TransitAccessMode.bike,
              ),
            ),
            // Long-press opens the max bike time sheet (like the date picker on
            // "Depart at"); confirming also enables this side.
            onLongPress: () => unawaited(
              _editBikeTime(
                context,
                controller,
                pre: true,
                initial: state.transitBikeMinutes,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: PlayChip(
            label: context.l10n.transitBikeFromStop,
            selected: state.transitPostMode == TransitAccessMode.bike,
            onTap: () => unawaited(
              controller.setTransitAccessModes(
                post: state.transitPostMode == TransitAccessMode.bike
                    ? TransitAccessMode.walk
                    : TransitAccessMode.bike,
              ),
            ),
            onLongPress: () => unawaited(
              _editBikeTime(
                context,
                controller,
                pre: false,
                initial: state.transitBikeMinutes,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Long-press on a bike chip: a sheet to set the longest bike leg (minutes).
  /// Confirming enables that side and applies the budget in one re-plan.
  Future<void> _editBikeTime(
    BuildContext context,
    RouteController controller, {
    required bool pre,
    required int initial,
  }) async {
    final int? picked = await showPlaySheet<int>(
      context,
      builder: (BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          PlaySpace.lg,
          0,
          PlaySpace.lg,
          PlaySpace.lg,
        ),
        child: _PlayBikeTimeSheet(
          initial: initial,
          title: pre
              ? context.l10n.transitMaxBikeToStop
              : context.l10n.transitMaxBikeFromStop,
        ),
      ),
    );
    if (picked == null) {
      return;
    }
    await controller.setTransitAccessModes(
      pre: pre ? TransitAccessMode.bike : null,
      post: pre ? null : TransitAccessMode.bike,
      minutes: picked,
    );
  }
}

/// The max bike leg sheet opened by a long press on a bike chip: a single
/// minute stepper. Confirming returns the chosen minutes (the caller enables the
/// side and re-plans); dismissing returns `null`.
class _PlayBikeTimeSheet extends StatefulWidget {
  const _PlayBikeTimeSheet({required this.initial, required this.title});

  final int initial;
  final String title;

  @override
  State<_PlayBikeTimeSheet> createState() => _PlayBikeTimeSheetState();
}

class _PlayBikeTimeSheetState extends State<_PlayBikeTimeSheet> {
  /// The stepper's granularity and the sensible bounds for a bike leg.
  static const int _step = 5;
  static const int _minMinutes = 5;
  static const int _maxMinutes = 240;

  late int _minutes = widget.initial.clamp(_minMinutes, _maxMinutes);

  void _shift(int delta) {
    setState(
      () => _minutes = (_minutes + delta).clamp(_minMinutes, _maxMinutes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.title, style: PlayType.title.copyWith(color: colors.ink)),
        const SizedBox(height: PlaySpace.xs),
        Text(
          context.l10n.transitMaxBikeBody,
          style: PlayType.caption.copyWith(color: colors.inkMuted),
        ),
        const SizedBox(height: PlaySpace.md),
        _TimeRow(
          title: context.l10n.transitUpTo,
          label: context.l10n.transitMinutes(_minutes),
          earlierSemanticLabel: context.l10n.transitLessTime,
          laterSemanticLabel: context.l10n.transitMoreTime,
          onEarlier: () => _shift(-_step),
          onLater: () => _shift(_step),
        ),
        const SizedBox(height: PlaySpace.lg),
        Row(
          children: <Widget>[
            Expanded(
              child: PlayButton(
                label: context.l10n.cancel,
                variant: PlayButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: PlaySpace.sm),
            Expanded(
              child: PlayButton(
                label: context.l10n.transitSet,
                onPressed: () => Navigator.of(context).pop(_minutes),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LabelledChips extends StatelessWidget {
  const _LabelledChips({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: 56,
          child: Text(
            label,
            style: PlayType.bodyStrong.copyWith(color: colors.ink),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: children),
          ),
        ),
      ],
    );
  }
}

class _TransitBody extends ConsumerWidget {
  const _TransitBody({required this.state});

  final RouteState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (state.status) {
      case RouteStatus.loading:
        return const _TransitLoadingSkeleton();
      case RouteStatus.error:
        final ({IconData icon, String text}) presentation = errorPresentation(
          state.error,
          fallback: context.l10n.couldNotFindJourney,
          l10n: context.l10n,
        );
        return _TransitError(
          icon: presentation.icon,
          message: presentation.text,
          onRetry: () =>
              unawaited(ref.read(routeControllerProvider.notifier).retry()),
        );
      case RouteStatus.idle:
        return const SizedBox.shrink();
      case RouteStatus.data:
        if (state.itineraries.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(context.l10n.noJourneysFound),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < state.itineraries.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TransitItineraryCard(
                  itinerary: state.itineraries[i],
                  selected: i == state.selectedItineraryIndex,
                  // Step 2: open the journey detail.
                  onTap: () => ref
                      .read(routeControllerProvider.notifier)
                      .openTransitDetail(i),
                ),
              ),
          ],
        );
    }
  }
}

class _TransitError extends StatelessWidget {
  const _TransitError({
    required this.message,
    required this.onRetry,
    this.icon = PlayIcons.error,
  });

  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: <Widget>[
          Icon(icon, color: PlayColors.of(context).inkFaint),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          PlayButton(
            label: context.l10n.retry,
            icon: PlayIcons.refresh,
            variant: PlayButtonVariant.ghost,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// The shimmering stand-in shown while public-transport journeys are being
/// planned: a few journey-card blocks in place of the list.
class _TransitLoadingSkeleton extends StatelessWidget {
  const _TransitLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < 3; i++) ...<Widget>[
            const ShimmerBox(height: 88, radius: 12),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
