import '../entities/cycling_options.dart';
import '../entities/lat_lon.dart';
import '../entities/route.dart';
import '../entities/travel_mode.dart';
import '../entities/walking_options.dart';

/// Computes routes. Implemented by the Valhalla adapter in `data/valhalla/`.
abstract interface class RoutingService {
  /// Routes through [waypoints] (origin first, destination last). Returns the
  /// primary route first and any alternatives after it.
  ///
  /// [cycling] tunes a bicycle route (`TravelMode.cycle`) and [walking] a
  /// pedestrian route (`TravelMode.walk`); each is ignored for every other mode.
  Future<List<Route>> route({
    required List<LatLon> waypoints,
    required TravelMode mode,
    CyclingOptions? cycling,
    WalkingOptions? walking,
  });
}
