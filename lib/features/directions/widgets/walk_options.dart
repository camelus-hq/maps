import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../domain/entities/walking_options.dart';
import '../../../l10n/l10n.dart';
import '../../../state/route.dart';
import '../../common/entity_labels.dart';
import '../../design/play.dart';
import 'route_options_common.dart';

/// The pedestrian cost options shown under the Walk travel mode: the walking
/// speed the ETA is based on, the lit-street and hills weights Valhalla's
/// pedestrian costing exposes, the roughest hiking trail grade allowed, and
/// who is walking. Every change re-plans the route; each control carries a
/// long-press tooltip explaining it.
class WalkOptionsPanel extends ConsumerWidget {
  const WalkOptionsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayColors colors = PlayColors.of(context);
    final WalkingOptions options = ref.watch(
      routeControllerProvider.select((RouteState s) => s.walking),
    );
    final RouteController controller = ref.read(
      routeControllerProvider.notifier,
    );
    // A slider drag updates the value without re-planning on every pixel; the
    // drag end re-plans once.
    void preview(WalkingOptions next) =>
        unawaited(controller.setWalkingOptions(next, replan: false));
    void commit(WalkingOptions next) =>
        unawaited(controller.setWalkingOptions(next));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            context.l10n.walkOptionWalking,
            style: PlayType.bodyStrong.copyWith(color: colors.primary),
          ),
        ),
        PlayOptionSlider(
          label: context.l10n.walkOptionSpeed,
          hint: '${options.effectiveWalkingSpeed.toStringAsFixed(1)} km/h',
          value: options.effectiveWalkingSpeed.clamp(
            WalkingOptions.minWalkingSpeed,
            WalkingOptions.maxWalkingSpeed,
          ),
          min: WalkingOptions.minWalkingSpeed,
          max: WalkingOptions.maxWalkingSpeed,
          // 0.1 km/h steps, so the default 5.1 km/h is representable.
          divisions:
              ((WalkingOptions.maxWalkingSpeed -
                          WalkingOptions.minWalkingSpeed) *
                      10)
                  .round(),
          tooltip: context.l10n.walkTooltipSpeed,
          onChanged: (double v) => preview(options.copyWith(walkingSpeed: v)),
          onChangeEnd: (double v) => commit(options.copyWith(walkingSpeed: v)),
        ),
        PlayOptionSlider(
          label: context.l10n.walkOptionLit,
          hint: context.l10n.walkWillingness(_weight(options.useLit)),
          value: options.useLit,
          tooltip: context.l10n.walkTooltipLit,
          onChanged: (double v) => preview(options.copyWith(useLit: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useLit: v)),
        ),
        PlayOptionSlider(
          label: context.l10n.walkOptionHills,
          hint: context.l10n.walkWillingness(_weight(options.useHills)),
          value: options.useHills,
          tooltip: context.l10n.walkTooltipHills,
          onChanged: (double v) => preview(options.copyWith(useHills: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useHills: v)),
        ),
        PlayOptionSlider(
          label: context.l10n.walkOptionMaxHiking,
          hint: context.l10n.walkDifficulty('${options.maxHikingDifficulty}'),
          value: options.maxHikingDifficulty.toDouble(),
          min: WalkingOptions.minHikingDifficulty.toDouble(),
          max: WalkingOptions.maxHikingDifficultyLimit.toDouble(),
          divisions:
              WalkingOptions.maxHikingDifficultyLimit -
              WalkingOptions.minHikingDifficulty,
          tooltip: context.l10n.walkTooltipHiking,
          onChanged: (double v) =>
              preview(options.copyWith(maxHikingDifficulty: v.round())),
          onChangeEnd: (double v) =>
              commit(options.copyWith(maxHikingDifficulty: v.round())),
        ),
        PlayOptionChooser<PedestrianType>(
          label: context.l10n.walkOptionPedestrianType,
          value: options.pedestrianType,
          options: PedestrianType.values,
          labelOf: (PedestrianType type) =>
              pedestrianTypeLabel(context.l10n, type),
          tooltip: context.l10n.walkTooltipType,
          // Follow the new type's default walking speed (Valhalla does the
          // same); the walker can still override it afterwards.
          onChanged: (PedestrianType type) => commit(
            options.copyWith(pedestrianType: type, clearWalkingSpeed: true),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: PlayButton(
            label: context.l10n.resetToDefaults,
            icon: PlayIcons.refresh,
            variant: PlayButtonVariant.ghost,
            size: PlayButtonSize.sm,
            // Dimmed once nothing is left to reset.
            onPressed: options == WalkingOptions.defaults
                ? null
                : () => commit(WalkingOptions.defaults),
          ),
        ),
      ],
    );
  }

  /// A willingness weight formatted like the reference panel (`0.5`, `1`).
  static String _weight(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}
