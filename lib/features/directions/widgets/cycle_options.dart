import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../domain/entities/cycling_options.dart';
import '../../../l10n/l10n.dart';
import '../../../state/route.dart';
import '../../common/entity_labels.dart';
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
            context.l10n.cycleOptionBike,
            style: PlayType.bodyStrong.copyWith(color: colors.primary),
          ),
        ),
        PlayOptionChooser<BicycleType>(
          label: context.l10n.cycleOptionType,
          value: options.bicycleType,
          options: BicycleType.values,
          labelOf: (BicycleType type) => bicycleTypeLabel(context.l10n, type),
          // Follow the new type's default cruising speed (Valhalla does the
          // same); the rider can still override it afterwards.
          onChanged: (BicycleType type) => commit(
            options.copyWith(bicycleType: type, clearCyclingSpeed: true),
          ),
        ),
        PlayOptionSlider(
          label: context.l10n.cycleOptionHills,
          hint: _weightHint(
            options.useHills,
            low: context.l10n.weightAvoid,
            high: context.l10n.weightPrefer,
          ),
          value: options.useHills,
          onChanged: (double v) => preview(options.copyWith(useHills: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useHills: v)),
        ),
        PlayOptionSlider(
          label: context.l10n.cycleOptionAvoidBadSurfaces,
          hint: '${(options.avoidBadSurfaces * 100).round()}%',
          value: options.avoidBadSurfaces,
          onChanged: (double v) =>
              preview(options.copyWith(avoidBadSurfaces: v)),
          onChangeEnd: (double v) =>
              commit(options.copyWith(avoidBadSurfaces: v)),
        ),
        PlayOptionSlider(
          label: context.l10n.cycleOptionRoads,
          hint: _weightHint(
            options.useRoads,
            low: context.l10n.weightPaths,
            high: context.l10n.cycleOptionRoads,
          ),
          value: options.useRoads,
          onChanged: (double v) => preview(options.copyWith(useRoads: v)),
          onChangeEnd: (double v) => commit(options.copyWith(useRoads: v)),
        ),
        PlayOptionSlider(
          label: context.l10n.cycleOptionSpeed,
          hint: '${options.effectiveCyclingSpeed.round()} km/h',
          value: options.effectiveCyclingSpeed.clamp(_minSpeed, _maxSpeed),
          min: _minSpeed,
          max: _maxSpeed,
          divisions: (_maxSpeed - _minSpeed).round(),
          onChanged: (double v) => preview(options.copyWith(cyclingSpeed: v)),
          onChangeEnd: (double v) => commit(options.copyWith(cyclingSpeed: v)),
        ),
        PlayOptionSwitch(
          label: context.l10n.cycleOptionAvoidEdges,
          subtitle: context.l10n.cycleOptionAvoidEdgesSubtitle,
          value: options.avoidEdges,
          onChanged: (bool value) =>
              commit(options.copyWith(avoidEdges: value)),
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
