import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/play/play_colors.dart';
import '../../../state/assistant.dart';

/// How the screen edge looks and moves in one [AssistantPhase].
///
/// Pure data so the "each state pulsates differently" rule is unit-testable:
/// listening breathes slowly in teal, thinking sweeps a faster sky-coloured
/// highlight around the rim, speaking breathes gently in the brand colour, and
/// error sits steady in coral.
@immutable
class AssistantEdgeStyle {
  const AssistantEdgeStyle({
    required this.tone,
    required this.minAlpha,
    required this.maxAlpha,
    required this.period,
    required this.width,
    required this.blur,
    required this.sweep,
  });

  final PlayTone tone;
  final double minAlpha;
  final double maxAlpha;
  final Duration period;
  final double width;
  final double blur;

  /// Whether the highlight travels around the rim (thinking) instead of just
  /// breathing in place.
  final bool sweep;

  /// The style for [phase].
  static AssistantEdgeStyle forPhase(AssistantPhase phase) => switch (phase) {
    AssistantPhase.listening => const AssistantEdgeStyle(
      tone: PlayTone.sky,
      minAlpha: 0.5,
      maxAlpha: 1,
      period: Duration(milliseconds: 2400),
      width: 10,
      blur: 26,
      sweep: false,
    ),
    AssistantPhase.thinking => const AssistantEdgeStyle(
      tone: PlayTone.lemon,
      minAlpha: 0.55,
      maxAlpha: 1,
      period: Duration(milliseconds: 1300),
      width: 11,
      blur: 28,
      sweep: true,
    ),
    AssistantPhase.speaking => const AssistantEdgeStyle(
      tone: PlayTone.teal,
      minAlpha: 0.45,
      maxAlpha: 0.95,
      period: Duration(milliseconds: 1900),
      width: 10,
      blur: 24,
      sweep: false,
    ),
    AssistantPhase.error => const AssistantEdgeStyle(
      tone: PlayTone.coral,
      minAlpha: 1,
      maxAlpha: 1,
      period: Duration(milliseconds: 2000),
      width: 10,
      blur: 26,
      sweep: false,
    ),
    AssistantPhase.closed => const AssistantEdgeStyle(
      tone: PlayTone.neutral,
      minAlpha: 0,
      maxAlpha: 0,
      period: Duration(milliseconds: 1000),
      width: 0,
      blur: 0,
      sweep: false,
    ),
  };

  /// The colour the rim glows in.
  ///
  /// The plane behind it is the `strong` block (dark in light mode, light in
  /// dark mode), so each phase's hue is pulled toward `onStrong` — the plane's
  /// own foreground, and therefore always contrasting — keeping just enough of
  /// the hue that the phases still read differently.
  Color colorFor(PlayColors colors) =>
      Color.lerp(colors.onStrong, colors.tone(tone).background, 0.45) ??
      colors.onStrong;

  /// The glow's opacity at [t] (0..1 through one period): a raised cosine, so it
  /// eases in and out rather than flickering.
  double alphaAt(double t) {
    if (maxAlpha <= minAlpha) {
      return minAlpha;
    }
    final double wave = 0.5 - 0.5 * math.cos(2 * math.pi * t);
    return minAlpha + (maxAlpha - minAlpha) * wave;
  }
}

/// Wraps [child] with a pulsating glow around the screen edges whose colour,
/// speed and motion follow the assistant [phase].
///
/// The glow is animation-local (a ticker); the *phase* it renders is app state,
/// so the two never disagree about what the assistant is doing.
class AssistantEdgeGlow extends StatefulWidget {
  const AssistantEdgeGlow({
    super.key,
    required this.phase,
    required this.child,
    this.padding = 10,
    this.radius = 36,
  });

  final AssistantPhase phase;
  final Widget child;
  final double padding;
  final double radius;

  @override
  State<AssistantEdgeGlow> createState() => _AssistantEdgeGlowState();
}

class _AssistantEdgeGlowState extends State<AssistantEdgeGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AssistantEdgeStyle.forPhase(widget.phase).period,
  )..repeat();

  @override
  void didUpdateWidget(AssistantEdgeGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase) {
      _controller
        ..stop()
        ..duration = AssistantEdgeStyle.forPhase(widget.phase).period
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _EdgeGlowPainter(
                animation: _controller,
                phase: widget.phase,
                colors: PlayColors.of(context),
                padding: widget.padding,
                radius: widget.radius,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EdgeGlowPainter extends CustomPainter {
  _EdgeGlowPainter({
    required this.animation,
    required this.phase,
    required this.colors,
    required this.padding,
    required this.radius,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final AssistantPhase phase;
  final PlayColors colors;
  final double padding;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final AssistantEdgeStyle style = AssistantEdgeStyle.forPhase(phase);
    if (style.width <= 0) {
      return;
    }
    final Rect rect = (Offset.zero & size).deflate(padding);
    if (rect.isEmpty) {
      return;
    }
    final double t = animation.value;
    final RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final Color color = style.colorFor(colors);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = style.width
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, style.blur);
    if (style.sweep) {
      // A soft highlight travelling around the rim makes "thinking" read as
      // activity rather than a slow breath.
      paint.shader = SweepGradient(
        transform: GradientRotation(t * 2 * math.pi),
        colors: <Color>[
          color.withValues(alpha: style.minAlpha),
          color.withValues(alpha: style.maxAlpha),
          color.withValues(alpha: style.minAlpha),
        ],
        stops: const <double>[0.0, 0.5, 1.0],
      ).createShader(rect);
    } else {
      paint.color = color.withValues(alpha: style.alphaAt(t));
    }
    canvas.drawRRect(rrect, paint);
    // A second, tighter pass over the rim keeps the edge crisp under the blur.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = style.width / 2
        ..color = color.withValues(
          alpha: (style.sweep ? style.maxAlpha : style.alphaAt(t)) * 0.9,
        ),
    );
  }

  @override
  bool shouldRepaint(_EdgeGlowPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.colors != colors ||
      oldDelegate.padding != padding ||
      oldDelegate.radius != radius;
}
