import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/camera.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';

/// [Camera.including] keeps the target fixed and only ever zooms out, so a
/// category browse eases the map until the found pins are on screen without
/// re-centring on them.
void main() {
  const Camera camera = Camera(
    target: LatLon(52.52, 13.405),
    zoom: 16,
    bearing: 30,
    tilt: 10,
  );
  const double width = 400;
  const double height = 800;

  test('returns the same camera when there are no points', () {
    expect(
      camera.including(const <LatLon>[], widthPx: width, heightPx: height),
      camera,
    );
  });

  test('leaves the camera alone when a point is already in view', () {
    final Camera fit = camera.including(
      const <LatLon>[LatLon(52.5209, 13.405)], // ~100 m north
      widthPx: width,
      heightPx: height,
    );
    expect(fit.zoom, camera.zoom);
    expect(fit.target, camera.target);
  });

  test('never zooms in, even with a point close by', () {
    const Camera wide = Camera(target: LatLon(52.52, 13.405), zoom: 10);
    final Camera fit = wide.including(
      const <LatLon>[LatLon(52.5245, 13.405)], // ~500 m north
      widthPx: width,
      heightPx: height,
    );
    expect(fit.zoom, wide.zoom);
  });

  test('zooms out so a far point comes into view, keeping the target', () {
    const LatLon far = LatLon(52.55, 13.405); // ~3.3 km north
    final Camera fit = camera.including(
      const <LatLon>[far],
      widthPx: width,
      heightPx: height,
    );

    expect(fit.zoom, lessThan(camera.zoom));
    expect(fit.target, camera.target);
    expect(fit.bearing, camera.bearing);
    expect(fit.tilt, camera.tilt);
    // The point really is on screen at the new pose (with the margin applied).
    final LatLonBounds view = LatLonBounds.fromCamera(
      fit,
      widthPx: width,
      heightPx: height,
    );
    expect(view.contains(far), isTrue);
  });

  test('honours an extreme viewport without throwing', () {
    final Camera fit = camera.including(
      const <LatLon>[LatLon(52.6, 13.5)],
      widthPx: double.nan,
      heightPx: 0,
    );
    expect(fit.zoom.isFinite, isTrue);
    expect(fit.target, camera.target);
  });
}
