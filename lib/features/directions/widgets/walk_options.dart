import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../domain/entities/walking_options.dart';
import '../../../state/route.dart';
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
            'Walking',
            style: PlayType.bodyStrong.copyWith(color: colors.primary),
          ),
        ),
        PlayOptionSlider(
          label: 'Walking Speed',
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
          tooltip: _speedTooltip,
          onChanged: (double v) => preview(options.copyWith(walkingSpeed: v)),
          onChangeEnd: (double v) => commit(options.copyWith(walkingSpeed: v)),
        ),
        PlayOptionSlider(
          label: 'Use Lit Streets',
          hint: '${_weight(options.useLit)} willingness',
          value: options.useLit,
          tooltip: _litTooltip,
          onChanged: (double v) => preview(options.copyWith(useLit: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useLit: v)),
        ),
        PlayOptionSlider(
          label: 'Use Hills',
          hint: '${_weight(options.useHills)} willingness',
          value: options.useHills,
          tooltip: _hillsTooltip,
          onChanged: (double v) => preview(options.copyWith(useHills: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useHills: v)),
        ),
        PlayOptionSlider(
          label: 'Maximum Hiking Difficulty',
          hint: '${options.maxHikingDifficulty} difficulty',
          value: options.maxHikingDifficulty.toDouble(),
          min: WalkingOptions.minHikingDifficulty.toDouble(),
          max: WalkingOptions.maxHikingDifficultyLimit.toDouble(),
          divisions:
              WalkingOptions.maxHikingDifficultyLimit -
              WalkingOptions.minHikingDifficulty,
          tooltip: _hikingTooltip,
          onChanged: (double v) =>
              preview(options.copyWith(maxHikingDifficulty: v.round())),
          onChangeEnd: (double v) =>
              commit(options.copyWith(maxHikingDifficulty: v.round())),
        ),
        PlayOptionChooser<PedestrianType>(
          label: 'Pedestrian Type',
          value: options.pedestrianType,
          options: PedestrianType.values,
          labelOf: (PedestrianType type) => type.label,
          tooltip: _typeTooltip,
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
            label: 'Reset to defaults',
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

  static const String _speedTooltip =
      'Sets the ETA, not the route. Default 5.1 km/h; wheelchair 4.0.';

  static const String _litTooltip =
      'After-dark preference. 0 ignores lighting; 1 avoids unlit streets.';

  static const String _hillsTooltip =
      'Climb preference. 0 avoids hills; 1 takes the shorter hilly path.';

  static const String _hikingTooltip =
      'Roughest OSM trail grade allowed (sac_scale 0–6); 5 = demanding '
      'hiking.';

  static const String _typeTooltip =
      'Routing profile: Foot, Wheelchair (step-free, slower) or Blind (extra '
      'crossing cues).';
}
