import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../domain/entities/walking_options.dart';
import '../../../state/route.dart';
import '../../design/play.dart';
import 'route_options_common.dart';

/// The pedestrian cost options shown under the Walk travel mode: who is
/// walking, the Hills / lit-street weights Valhalla's pedestrian costing
/// exposes, the walking speed the ETA is based on, and the roughest hiking
/// trail grade allowed. Every change re-plans the route; each control carries a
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
        PlayOptionSlider(
          label: 'Use Hills',
          hint: '${_weight(options.useHills)} willingness',
          value: options.useHills,
          tooltip: _hillsTooltip,
          onChanged: (double v) => preview(options.copyWith(useHills: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useHills: v)),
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
      ],
    );
  }

  /// A willingness weight formatted like the reference panel (`0.5`, `1`).
  static String _weight(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  static const String _typeTooltip =
      'Who is walking. Foot is normal walking; Wheelchair prefers step-free '
      'ways and walks slower; Blind adds extra crossing and obstacle '
      'announcements.';

  static const String _hillsTooltip =
      'How willing you are to climb hills. 0 avoids hills even when that makes '
      'the route longer; 1 takes hills when they are more direct.';

  static const String _litTooltip =
      'How much to prefer streets with lighting — handy after dark. 0 ignores '
      'lighting; 1 avoids unlit streets where a lit alternative exists.';

  static const String _speedTooltip =
      'Your average walking speed in km/h. It changes the estimated time, not '
      'the route. Valhalla assumes 5.1 km/h (4.0 km/h for a wheelchair).';

  static const String _hikingTooltip =
      'The roughest OSM hiking trail grade allowed (sac_scale 0–6). Higher '
      'values permit steeper, rougher mountain paths; 5 allows demanding '
      'hiking.';
}
