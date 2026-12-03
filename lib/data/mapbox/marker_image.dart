import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Draws our own teardrop map pin (no third-party icon assets) and returns it as
/// PNG bytes for the Mapbox point-annotation manager.
///
/// The silhouette is the reference pin in `assets/pin/location-pin.svg`: a round
/// head whose lower half tapers into a short tail, with a circular hole punched
/// through the head. The pin is anchored at its tip (`IconAnchor.BOTTOM`) so the
/// point of the drop sits exactly on the coordinate — the image has no padding
/// below the tip.
Future<Uint8List> buildOriginalMarkerImage({required int argb}) {
  return _encodePin(argb: argb, star: false);
}

/// Draws our own "saved place" pin (same teardrop, with a white star inside).
Future<Uint8List> buildOriginalStarMarkerImage({required int argb}) {
  return _encodePin(argb: argb, star: true);
}

/// Draws our own translucent "device heading" cone (no third-party art) and
/// returns it as PNG bytes for the Mapbox location puck's `bearingImage`.
///
/// The cone's apex sits at the image centre and it opens upward, so when the
/// puck rotates it to the device heading the point stays on the location and
/// the wedge points the way the phone is facing (mirroring Google Maps'
/// heading beam with our own colours).
Future<Uint8List> buildOriginalHeadingConeImage({required int argb}) {
  return _encodeHeadingCone(argb: argb);
}

/// The reference pin's viewBox, from `assets/pin/location-pin.svg`.
const double _viewWidth = 144;
const double _viewHeight = 184;

/// Rendered size of a pin image: the reference viewBox at half scale, so the
/// canvas is 72 x 92 logical pixels with the tip on the bottom edge (no padding
/// below it, so `IconAnchor.BOTTOM` pins the tip exactly on the coordinate).
const double _pinScale = 0.5;
const double _pinWidth = _viewWidth * _pinScale; // 72
const double _pinHeight = _viewHeight * _pinScale; // 92

/// The reference pin's head: a circle centred at (72, 72) in view units. The
/// result pin punches a concentric hole (radius 26) through it; the saved pin
/// fills that circle white and drops a star inside.
const ui.Offset _pinHead = ui.Offset(72, 72);
const double _pinHoleRadius = 26;
const double _pinTipY = _viewHeight; // 184

Future<Uint8List> _encodePin({required int argb, required bool star}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final ui.Canvas canvas = ui.Canvas(recorder);
  canvas.clipRect(ui.Rect.fromLTRB(0, 0, _pinWidth, _pinHeight));
  // Everything below is drawn in the reference viewBox and scaled to fit.
  canvas.scale(_pinScale);

  final ui.Color colour = ui.Color(argb);
  if (star) {
    // Saved-place pin: a solid teardrop with a white disc holding a star in the
    // head (the reference hole is filled in, not punched through).
    canvas.drawPath(
      _pinPath(),
      ui.Paint()
        ..color = colour
        ..isAntiAlias = true,
    );
    canvas.drawCircle(
      _pinHead,
      _pinHoleRadius,
      ui.Paint()
        ..color = const ui.Color(0xFFFFFFFF)
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      _starPath(_pinHead, _pinHoleRadius * 0.66, _pinHoleRadius * 0.27),
      ui.Paint()
        ..color = colour
        ..isAntiAlias = true,
    );
  } else {
    // Result pin: the reference silhouette with its concentric hole, so the
    // basemap shows through exactly as the SVG's even-odd fill does.
    final ui.Path pin = _pinPath();
    pin.addOval(ui.Rect.fromCircle(center: _pinHead, radius: _pinHoleRadius));
    pin.fillType = ui.PathFillType.evenOdd;
    canvas.drawPath(
      pin,
      ui.Paint()
        ..color = colour
        ..isAntiAlias = true,
    );
  }

  final ui.Picture picture = recorder.endRecording();
  try {
    final ui.Image image = await picture.toImage(
      _pinWidth.toInt(),
      _pinHeight.toInt(),
    );
    try {
      final ByteData? data = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (data == null) {
        throw StateError('Could not encode the marker image');
      }
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

const double _coneSize = 160;
const ui.Offset _coneApex = ui.Offset(_coneSize / 2, _coneSize / 2);
const double _coneRadius = 70;
const double _coneHalfAngle = 32 * math.pi / 180;

Future<Uint8List> _encodeHeadingCone({required int argb}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final ui.Canvas canvas = ui.Canvas(recorder);
  canvas.clipRect(ui.Rect.fromLTRB(0, 0, _coneSize, _coneSize));

  const double up = -math.pi / 2;
  final ui.Offset left = ui.Offset(
    _coneApex.dx + _coneRadius * math.cos(up - _coneHalfAngle),
    _coneApex.dy + _coneRadius * math.sin(up - _coneHalfAngle),
  );
  final ui.Path wedge = ui.Path()
    ..moveTo(_coneApex.dx, _coneApex.dy)
    ..lineTo(left.dx, left.dy)
    ..arcTo(
      ui.Rect.fromCircle(center: _coneApex, radius: _coneRadius),
      up - _coneHalfAngle,
      _coneHalfAngle * 2,
      false,
    )
    ..close();

  // Soft fade from the apex outward so the beam reads as a glow, not a hard
  // triangle (our own look, not a copy of anyone's artwork).
  final ui.Paint paint = ui.Paint()
    ..isAntiAlias = true
    ..shader = ui.Gradient.radial(
      _coneApex,
      _coneRadius,
      <ui.Color>[
        ui.Color(argb).withValues(alpha: 0.7),
        ui.Color(argb).withValues(alpha: 0.28),
        ui.Color(argb).withValues(alpha: 0),
      ],
      <double>[0, 0.55, 1],
    );
  canvas.drawPath(wedge, paint);

  final ui.Picture picture = recorder.endRecording();
  try {
    final ui.Image image = await picture.toImage(
      _coneSize.toInt(),
      _coneSize.toInt(),
    );
    try {
      final ByteData? data = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (data == null) {
        throw StateError('Could not encode the heading cone image');
      }
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

/// The reference pin's outer silhouette (`assets/pin/location-pin.svg`): a round
/// head of radius 72 centred at (72, 72) whose lower half tapers through two
/// cubic curves to a point at (72, 184). Coordinates are in the 144 x 184 view.
ui.Path _pinPath() {
  return ui.Path()
    ..moveTo(72, 0)
    ..cubicTo(111.765, 0, 144, 32.235, 144, 72)
    ..cubicTo(144, 113, 105, 158, 72, _pinTipY)
    ..cubicTo(39, 158, 0, 113, 0, 72)
    ..cubicTo(0, 32.235, 32.235, 0, 72, 0)
    ..close();
}

/// Builds a 5-pointed star centred at [center] with outer/inner radii.
ui.Path _starPath(ui.Offset center, double outer, double inner) {
  final ui.Path path = ui.Path();
  const int points = 5;
  for (int i = 0; i < points * 2; i++) {
    final double radius = i.isEven ? outer : inner;
    final double angle = -math.pi / 2 + i * math.pi / points;
    final ui.Offset p = ui.Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  return path;
}
