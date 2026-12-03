import 'dart:math' as math;

import 'lat_lon.dart';

/// The map camera pose.
class Camera {
  const Camera({
    required this.target,
    this.zoom = 12,
    this.bearing = 0,
    this.tilt = 0,
  });

  final LatLon target;
  final double zoom;

  /// Degrees clockwise from north.
  final double bearing;

  /// Degrees from vertical.
  final double tilt;

  Camera copyWith({
    LatLon? target,
    double? zoom,
    double? bearing,
    double? tilt,
  }) => Camera(
    target: target ?? this.target,
    zoom: zoom ?? this.zoom,
    bearing: bearing ?? this.bearing,
    tilt: tilt ?? this.tilt,
  );

  /// A copy of this camera that keeps its target, bearing and tilt but is
  /// zoomed **out** (never in) so every point in [points] falls inside a
  /// viewport of [widthPx] × [heightPx] logical pixels.
  ///
  /// Used after a category browse: the map stays where the user is looking —
  /// it is not re-centred on the results — and merely eases out until the
  /// found pins come into view. A view that already contains every point is
  /// returned unchanged. [margin] (a fraction of the span) keeps the pins off
  /// the very edge.
  ///
  /// The zoom is derived from the same Web-Mercator metres-per-pixel formula as
  /// `LatLonBounds.fromCamera`, solved for the zoom rather than the bounds.
  Camera including(
    List<LatLon> points, {
    required double widthPx,
    required double heightPx,
    double margin = 0.35,
  }) {
    if (points.isEmpty) {
      return this;
    }
    final double safeWidth = widthPx.isFinite && widthPx > 0 ? widthPx : 360;
    final double safeHeight = heightPx.isFinite && heightPx > 0
        ? heightPx
        : 640;
    final double lat = target.latitude.clamp(-85.0, 85.0);
    final double latRadians = lat * math.pi / 180;
    final double cosLat = math.cos(latRadians).abs().clamp(0.01, 1.0);
    const double metresPerDegreeLat = 111320;
    final double metresPerDegreeLon = metresPerDegreeLat * cosLat;
    double halfHeightMetres = 0;
    double halfWidthMetres = 0;
    for (final LatLon point in points) {
      halfHeightMetres = math.max(
        halfHeightMetres,
        (point.latitude - lat).abs() * metresPerDegreeLat,
      );
      halfWidthMetres = math.max(
        halfWidthMetres,
        (point.longitude - target.longitude).abs() * metresPerDegreeLon,
      );
    }
    final double padding = 1 + (margin.isFinite && margin > 0 ? margin : 0);
    halfHeightMetres *= padding;
    halfWidthMetres *= padding;

    // metres/pixel at zoom z is 156543.03392·cos(lat) / 2^z; a half-viewport of
    // sidePx/2 pixels must cover halfSpanMetres, so solve for z.
    double zoomFor(double halfSpanMetres, double sidePx) {
      if (halfSpanMetres <= 0) {
        return double.infinity;
      }
      return math.log(156543.03392 * cosLat * (sidePx / 2) / halfSpanMetres) /
          math.ln2;
    }

    final double limit = math.min(
      zoomFor(halfHeightMetres, safeHeight),
      zoomFor(halfWidthMetres, safeWidth),
    );
    final double zoom = math.min(this.zoom, limit).clamp(0.0, 22.0);
    return copyWith(zoom: zoom);
  }

  @override
  String toString() =>
      'Camera(target: $target, zoom: $zoom, bearing: $bearing, tilt: $tilt)';
}
