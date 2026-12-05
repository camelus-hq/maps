import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../domain/entities/cycling_options.dart';
import '../../../state/route.dart';
import '../../design/play.dart';
import 'route_options_common.dart';

/// The bicycle cost options shown under the Cycle travel mode: the kind of
/// bike, and the Hills / surface / road / speed weights Valhalla's bicycle
/// costing exposes. Every change re-plans the route.
class CycleOptionsPanel extends ConsumerWidget {
  const CycleOptionsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayColors colors = PlayColors.of(context);
    final CyclingOptions options = ref.watch(
      routeControllerProvider.select((RouteState s) => s.cycling),
    );
    final RouteController controller = ref.read(
      routeControllerProvider.notifier,
    );
    // A slider drag updates the value without re-planning on every pixel; the
    // drag end re-plans once.
    void preview(CyclingOptions next) =>
        unawaited(controller.setCyclingOptions(next, replan: false));
    void commit(CyclingOptions next) =>
        unawaited(controller.setCyclingOptions(next));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            'Bike',
            style: PlayType.bodyStrong.copyWith(color: colors.primary),
          ),
        ),
        PlayOptionChooser<BicycleType>(
          label: 'Type',
          value: options.bicycleType,
          options: BicycleType.values,
          labelOf: (BicycleType type) => type.label,
          // Follow the new type's default cruising speed (Valhalla does the
          // same); the rider can still override it afterwards.
          onChanged: (BicycleType type) => commit(
            options.copyWith(bicycleType: type, clearCyclingSpeed: true),
          ),
        ),
        PlayOptionSlider(
          label: 'Hills',
          hint: _weightHint(options.useHills, low: 'Avoid', high: 'Prefer'),
          value: options.useHills,
          onChanged: (double v) => preview(options.copyWith(useHills: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useHills: v)),
        ),
        PlayOptionSlider(
          label: 'Avoid bad surfaces',
          hint: '${(options.avoidBadSurfaces * 100).round()}%',
          value: options.avoidBadSurfaces,
          onChanged: (double v) =>
              preview(options.copyWith(avoidBadSurfaces: v)),
          onChangeEnd: (double v) =>
              commit(options.copyWith(avoidBadSurfaces: v)),
        ),
        PlayOptionSlider(
          label: 'Roads',
          hint: _weightHint(options.useRoads, low: 'Paths', high: 'Roads'),
          value: options.useRoads,
          onChanged: (double v) => preview(options.copyWith(useRoads: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useRoads: v)),
        ),
        PlayOptionSlider(
          label: 'Speed',
          hint: '${options.effectiveCyclingSpeed.round()} km/h',
          value: options.effectiveCyclingSpeed.clamp(_minSpeed, _maxSpeed),
          min: _minSpeed,
          max: _maxSpeed,
          divisions: (_maxSpeed - _minSpeed).round(),
          onChanged: (double v) => preview(options.copyWith(cyclingSpeed: v)),
          onChangeEnd: (double v) => commit(options.copyWith(cyclingSpeed: v)),
        ),
        PlayOptionSwitch(
          label: 'Avoid edges',
          subtitle: 'Skip dead-end roads',
          value: options.avoidEdges,
          onChanged: (bool value) =>
              commit(options.copyWith(avoidEdges: value)),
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
            onPressed: options == CyclingOptions.defaults
                ? null
                : () => commit(CyclingOptions.defaults),
          ),
        ),
      ],
    );
  }

  static const double _minSpeed = 5;
  static const double _maxSpeed = 45;

  static String _weightHint(
    double value, {
    required String low,
    required String high,
  }) {
    if (value <= 0.01) {
      return low;
    }
    if (value >= 0.99) {
      return high;
    }
    return '${(value * 100).round()}%';
  }
}
