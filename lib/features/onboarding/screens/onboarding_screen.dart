import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/legal_links.dart';
import '../../../l10n/l10n.dart';
import '../../../state/ports.dart';
import '../../../state/settings.dart';
import '../../design/play.dart';

/// First-run onboarding, in three steps: accept the terms of service and privacy
/// policy, a heads-up that this is alpha software (with a pointing arrow at the
/// feedback banner), then decide whether to share the device location.
///
/// The location permission is requested **only** when the user taps "Allow
/// location & continue" — nothing here reads the location at launch, so the OS
/// permission prompt waits for the user's choice.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _OnboardingStep { terms, alpha, location }

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _OnboardingStep _step = _OnboardingStep.terms;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return PlayScaffold(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Centred when the step fits, scrollable when it doesn't (a short
          // phone, a large accessibility font, a long translation). The
          // min-height box keeps the vertical centring; the scroll view keeps
          // the tallest step — the alpha welcome — from overflowing.
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(PlaySpace.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: switch (_step) {
                          _OnboardingStep.terms => _terms(colors),
                          _OnboardingStep.alpha => _alpha(colors),
                          _OnboardingStep.location => _location(colors),
                        },
                      ),
                    ),
                  ),
                ),
          ),
          // A hand-drawn arrow pointing up to the `alpha <version>` ribbon, which
          // floats over every route (see `AlphaBannerHost`). It is decorative and
          // never takes a tap, so the buttons below stay reachable.
          if (_step == _OnboardingStep.alpha)
            Positioned(
              top: 0,
              right: 0,
              child: IgnorePointer(
                child: _AlphaBannerArrow(color: colors.coral),
              ),
            ),
        ],
      ),
    );
  }

  /// Step 1: the terms of service and privacy policy must be accepted before
  /// the app is used.
  List<Widget> _terms(PlayColors colors) => <Widget>[
    Icon(PlayIcons.brand, size: 72, color: colors.primary),
    const SizedBox(height: PlaySpace.xl),
    Text(
      context.l10n.onboardingWelcome,
      textAlign: TextAlign.center,
      style: PlayType.headline.copyWith(color: colors.ink),
    ),
    const SizedBox(height: PlaySpace.md),
    Text(
      context.l10n.onboardingTagline,
      textAlign: TextAlign.center,
      style: PlayType.body.copyWith(color: colors.ink),
    ),
    const SizedBox(height: PlaySpace.xxl),
    PlayButton(
      label: context.l10n.onboardingAccept,
      icon: PlayIcons.arrowRight,
      size: PlayButtonSize.lg,
      expand: true,
      onPressed: () => setState(() => _step = _OnboardingStep.alpha),
    ),
    const SizedBox(height: PlaySpace.md),
    _LegalNotice(colors: colors),
  ];

  /// Step 2: a welcome to the alpha, explaining that bugs are reported through
  /// the tappable banner in the top-right corner, and which regions are live.
  List<Widget> _alpha(PlayColors colors) => <Widget>[
    Icon(PlayIcons.alpha, size: 72, color: colors.primary),
    const SizedBox(height: PlaySpace.xl),
    Text(
      context.l10n.onboardingAlphaTitle,
      textAlign: TextAlign.center,
      style: PlayType.headline.copyWith(color: colors.ink),
    ),
    const SizedBox(height: PlaySpace.md),
    Text(
      context.l10n.onboardingAlphaBody,
      textAlign: TextAlign.center,
      style: PlayType.body.copyWith(color: colors.ink),
    ),
    const SizedBox(height: PlaySpace.xl),
    _RegionList(colors: colors),
    const SizedBox(height: PlaySpace.xxl),
    PlayButton(
      label: context.l10n.onboardingContinue,
      icon: PlayIcons.arrowRight,
      size: PlayButtonSize.lg,
      expand: true,
      onPressed: () => setState(() => _step = _OnboardingStep.location),
    ),
  ];

  /// Step 3: the location rationale, shown only after the terms are accepted.
  List<Widget> _location(PlayColors colors) => <Widget>[
    Icon(PlayIcons.locate, size: 72, color: colors.primary),
    const SizedBox(height: PlaySpace.xl),
    Text(
      context.l10n.onboardingLocationTitle,
      textAlign: TextAlign.center,
      style: PlayType.headline.copyWith(color: colors.ink),
    ),
    const SizedBox(height: PlaySpace.md),
    Text(
      context.l10n.onboardingLocationBody,
      textAlign: TextAlign.center,
      style: PlayType.body.copyWith(color: colors.ink),
    ),
    const SizedBox(height: PlaySpace.sm),
    Text(
      context.l10n.onboardingLocationPrivacy,
      textAlign: TextAlign.center,
      style: PlayType.caption.copyWith(color: colors.inkMuted),
    ),
    const SizedBox(height: PlaySpace.xxl),
    PlayButton(
      label: context.l10n.onboardingAllowLocation,
      icon: PlayIcons.locate,
      size: PlayButtonSize.lg,
      expand: true,
      onPressed: () => unawaited(_finish(requestLocation: true)),
    ),
    const SizedBox(height: PlaySpace.sm),
    PlayButton(
      label: context.l10n.onboardingNotNow,
      variant: PlayButtonVariant.ghost,
      expand: true,
      onPressed: () => unawaited(_finish(requestLocation: false)),
    ),
  ];

  Future<void> _finish({required bool requestLocation}) async {
    await ref.read(setOnboardingSeenProvider)(true);
    if (requestLocation) {
      // Prompts for permission; the service degrades to "no fix" if refused.
      unawaited(ref.read(locationServiceProvider).lastKnown());
    }
  }
}

/// The small "if you continue you accept…" line under the accept button, with
/// the terms and privacy policy as inline links.
class _LegalNotice extends ConsumerWidget {
  const _LegalNotice({required this.colors});

  final PlayColors colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextStyle base = PlayType.caption.copyWith(color: colors.inkMuted);
    final TextStyle link = base.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(context.l10n.onboardingLegalPrefix, style: base),
        _LegalLink(
          label: context.l10n.legalTerms,
          style: link,
          onTap: () =>
              ref.read(externalActionsProvider).openWebsite(LegalLinks.terms),
        ),
        Text(context.l10n.onboardingLegalAnd, style: base),
        _LegalLink(
          label: context.l10n.legalPrivacy,
          style: link,
          onTap: () =>
              ref.read(externalActionsProvider).openWebsite(LegalLinks.privacy),
        ),
        Text('.', style: base),
      ],
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final Future<bool> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => unawaited(onTap()),
      child: Semantics(
        link: true,
        label: label,
        child: Text(label, style: style),
      ),
    );
  }
}

/// The regions the map data currently covers, as a labelled row of tags.
class _RegionList extends StatelessWidget {
  const _RegionList({required this.colors});

  final PlayColors colors;

  @override
  Widget build(BuildContext context) {
    final List<String> regions = <String>[
      context.l10n.regionGermany,
      context.l10n.regionPoland,
      context.l10n.regionAustria,
    ];
    return PlaySurface(
      tone: PlayTone.sunken,
      radius: PlayRadii.md,
      shadow: PlayShadow.none,
      borderWidth: 1,
      padding: const EdgeInsets.symmetric(
        horizontal: PlaySpace.lg,
        vertical: PlaySpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            context.l10n.onboardingAlphaRegionsTitle.toUpperCase(),
            textAlign: TextAlign.center,
            style: PlayType.overline.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: PlaySpace.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: PlaySpace.sm,
            runSpacing: PlaySpace.sm,
            children: <Widget>[
              for (final String region in regions)
                PlayTag(
                  label: region,
                  tone: PlayTone.soft,
                  icon: PlayIcons.place,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A hand-drawn, slightly curled arrow that curves up toward the top-right
/// corner, where the tappable `alpha` banner sits. Decorative only.
class _AlphaBannerArrow extends StatelessWidget {
  const _AlphaBannerArrow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      height: 132,
      child: CustomPaint(painter: _AlphaArrowPainter(color: color)),
    );
  }
}

class _AlphaArrowPainter extends CustomPainter {
  _AlphaArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // A lazy S-curve: it starts low on the left, dips, then sweeps up into the
    // corner. The control points are offset from the straight line so the bend
    // reads as drawn by hand rather than ruled.
    final Offset tail = Offset(w * 0.14, h * 0.86);
    final Offset head = Offset(w * 0.72, h * 0.26);
    final Path path = Path()
      ..moveTo(tail.dx, tail.dy)
      ..cubicTo(w * 0.06, h * 0.46, w * 0.34, h * 0.52, w * 0.52, h * 0.4)
      ..cubicTo(w * 0.62, h * 0.33, w * 0.66, h * 0.28, head.dx, head.dy);
    canvas.drawPath(path, stroke);

    // Two barbs opening back along the curve's tangent, so the head tracks the
    // curve instead of sitting square to the box.
    final double angle = math.atan2(head.dy - h * 0.28, head.dx - w * 0.66);
    const double barb = 15;
    const double spread = 0.55;
    canvas.drawLine(
      head,
      head - Offset(math.cos(angle - spread), math.sin(angle - spread)) * barb,
      stroke,
    );
    canvas.drawLine(
      head,
      head - Offset(math.cos(angle + spread), math.sin(angle + spread)) * barb,
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _AlphaArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}
