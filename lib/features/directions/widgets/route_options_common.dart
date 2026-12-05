import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../design/play.dart';

/// Shared controls for the travel-mode cost-option panels (Bike, Walk): a
/// chooser row for an enum, a labelled slider with a live hint and an optional
/// tooltip, and the on/off row both panels can use.

/// A labelled row that opens a play sheet of [options]; the current value is
/// shown on the right. Used for the bicycle and pedestrian type choosers.
class PlayOptionChooser<T> extends StatelessWidget {
  const PlayOptionChooser({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.tooltip,
  });

  final String label;
  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final String? tip = tooltip;
    return PlayRow(
      label: label,
      labelTrailing: tip == null ? null : _TooltipIcon(message: tip),
      showChevron: false,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            labelOf(value),
            style: PlayType.body.copyWith(color: colors.ink),
          ),
          const SizedBox(width: 4),
          Icon(PlayIcons.expandMore, size: 16, color: colors.inkFaint),
        ],
      ),
      onTap: () => unawaited(_choose(context)),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final T? picked = await showPlaySheet<T>(
      context,
      builder: (BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          PlaySpace.lg,
          0,
          PlaySpace.lg,
          PlaySpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final T option in options)
              PlayRow(
                label: labelOf(option),
                showChevron: false,
                trailing: option == value
                    ? Icon(
                        PlayIcons.check,
                        size: 20,
                        color: PlayColors.of(context).primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }
}

/// A labelled play slider with a live hint on the right and an optional
/// explanatory tooltip (a long-press "?" beside the label).
class PlayOptionSlider extends StatelessWidget {
  const PlayOptionSlider({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions = 20,
    this.tooltip,
  });

  final String label;
  final String hint;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;
  final double min;
  final double max;
  final int divisions;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final String? tip = tooltip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PlayType.body.copyWith(color: colors.ink),
                    ),
                  ),
                  if (tip != null) ...<Widget>[
                    const SizedBox(width: 4),
                    _TooltipIcon(message: tip),
                  ],
                ],
              ),
            ),
            const SizedBox(width: PlaySpace.sm),
            Text(
              hint,
              style: PlayType.caption.copyWith(color: colors.inkMuted),
            ),
          ],
        ),
        _PlaySlider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
        ),
      ],
    );
  }
}

/// A labelled on/off row with a [PlaySwitch] and an optional tooltip.
class PlayOptionSwitch extends StatelessWidget {
  const PlayOptionSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.tooltip,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final String? sub = subtitle;
    final String? tip = tooltip;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      label,
                      style: PlayType.body.copyWith(color: colors.ink),
                    ),
                  ),
                  if (tip != null) ...<Widget>[
                    const SizedBox(width: 4),
                    _TooltipIcon(message: tip),
                  ],
                ],
              ),
              if (sub != null)
                Text(
                  sub,
                  style: PlayType.caption.copyWith(color: colors.inkMuted),
                ),
            ],
          ),
        ),
        PlaySwitch(value: value, semanticLabel: label, onChanged: onChanged),
      ],
    );
  }
}

/// The "?" affordance beside an option's label: a long-press reveals [message].
class _TooltipIcon extends StatelessWidget {
  const _TooltipIcon({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PlayTooltip(
      message: message,
      child: Icon(
        PlayIcons.help,
        size: 15,
        color: PlayColors.of(context).inkFaint,
      ),
    );
  }
}

/// The play slider: a recessed track, a brand-coloured fill and a round thumb.
///
/// A hand-rolled replacement for Material's `Slider` (the play kit ships no
/// slider yet), supporting [min]/[max]/[divisions] and reporting a preview on
/// drag with a single commit at the end.
class _PlaySlider extends StatefulWidget {
  const _PlaySlider({
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  State<_PlaySlider> createState() => _PlaySliderState();
}

class _PlaySliderState extends State<_PlaySlider> {
  static const double _thumb = 24;

  /// The value being dragged, shown instead of [widget.value] until released.
  double? _dragValue;

  double get _value => _dragValue ?? widget.value;

  double _valueFor(double dx, double width) {
    final double track = (width - _thumb).clamp(1, double.infinity);
    final double t = ((dx - _thumb / 2) / track).clamp(0.0, 1.0);
    final double raw = widget.min + t * (widget.max - widget.min);
    if (widget.divisions > 0) {
      final double step = (widget.max - widget.min) / widget.divisions;
      final double snapped =
          widget.min + ((raw - widget.min) / step).round() * step;
      return snapped.clamp(widget.min, widget.max);
    }
    return raw.clamp(widget.min, widget.max);
  }

  void _update(double dx, double width) {
    final double next = _valueFor(dx, width);
    setState(() => _dragValue = next);
    widget.onChanged(next);
  }

  void _commit() {
    final double? next = _dragValue;
    if (next == null) {
      return;
    }
    setState(() => _dragValue = null);
    widget.onChangeEnd(next);
  }

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final double span = widget.max - widget.min;
    final double fraction = span <= 0
        ? 0
        : ((_value - widget.min) / span).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails d) => _update(d.localPosition.dx, width),
          onTapUp: (TapUpDetails _) => _commit(),
          onHorizontalDragStart: (DragStartDetails d) =>
              _update(d.localPosition.dx, width),
          onHorizontalDragUpdate: (DragUpdateDetails d) =>
              _update(d.localPosition.dx, width),
          onHorizontalDragEnd: (DragEndDetails _) => _commit(),
          onHorizontalDragCancel: _commit,
          child: SizedBox(
            height: _thumb,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: <Widget>[
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.surfaceSunken,
                    borderRadius: BorderRadius.circular(PlayRadii.pill),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: fraction,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(PlayRadii.pill),
                    ),
                  ),
                ),
                Positioned(
                  left: fraction * (width - _thumb),
                  child: Container(
                    width: _thumb,
                    height: _thumb,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primary,
                      border: Border.all(color: colors.surface, width: 3),
                      boxShadow: PlayShadow.soft.resolve(colors),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
