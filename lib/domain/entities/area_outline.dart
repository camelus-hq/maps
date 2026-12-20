import 'dart:math' as math;

import 'lat_lon.dart';
import 'lat_lon_bounds.dart';

/// One filled part of an [AreaOutline]: an outer boundary with optional holes.
///
/// A city boundary can be a multipolygon (the mainland plus exclaves) and can
/// have enclaves punched out of it; each [AreaPolygon] is one filled part and
/// every ring in [holes] is subtracted from it by the map renderer.
class AreaPolygon {
  const AreaPolygon({required this.outer, this.holes = const <List<LatLon>>[]});

  /// The outer ring, drawn as a closed shape (the renderer closes it whether or
  /// not the first vertex is repeated at the end).
  final List<LatLon> outer;

  /// Inner rings punched out of [outer].
  final List<List<LatLon>> holes;

  /// A ring needs at least three distinct vertices to enclose any area.
  bool get isDrawable => outer.length >= 3;
}

/// The geometry drawn when an **area** result (a region, city or street) is
/// selected: filled polygons with holes plus open polylines.
///
/// It is plain data — the domain decides *what* an area looks like, the map
/// adapter decides how to paint it. [AreaOutline.rectangle] is the coarse
/// fallback the app draws immediately (and when the exact boundary cannot be
/// fetched) from the geocoder's reported extent.
class AreaOutline {
  const AreaOutline({
    this.areas = const <AreaPolygon>[],
    this.lines = const <List<LatLon>>[],
  });

  /// Filled polygons (a city boundary, a building footprint…).
  final List<AreaPolygon> areas;

  /// Open polylines (a street, which is a thin line rather than an enclosure).
  final List<List<LatLon>> lines;

  /// A single filled rectangle covering [bounds].
  factory AreaOutline.rectangle(LatLonBounds bounds) => AreaOutline(
    areas: <AreaPolygon>[
      AreaPolygon(
        outer: <LatLon>[
          LatLon(bounds.south, bounds.west),
          LatLon(bounds.south, bounds.east),
          LatLon(bounds.north, bounds.east),
          LatLon(bounds.north, bounds.west),
          LatLon(bounds.south, bounds.west),
        ],
      ),
    ],
  );

  bool get isEmpty => areas.isEmpty && lines.isEmpty;

  bool get isNotEmpty => !isEmpty;

  /// The rectangle covering every drawn vertex, or `null` when nothing is
  /// drawable (so a caller can still fit the camera to the coarse bounds).
  LatLonBounds? get bounds {
    double? north;
    double? south;
    double? east;
    double? west;

    void include(LatLon point) {
      north = math.max(north ?? point.latitude, point.latitude);
      south = math.min(south ?? point.latitude, point.latitude);
      east = math.max(east ?? point.longitude, point.longitude);
      west = math.min(west ?? point.longitude, point.longitude);
    }

    for (final AreaPolygon area in areas) {
      area.outer.forEach(include);
      for (final List<LatLon> hole in area.holes) {
        hole.forEach(include);
      }
    }
    for (final List<LatLon> line in lines) {
      line.forEach(include);
    }
    final double? minLat = south;
    final double? maxLat = north;
    final double? minLon = west;
    final double? maxLon = east;
    if (minLat == null || maxLat == null || minLon == null || maxLon == null) {
      return null;
    }
    return LatLonBounds(
      north: maxLat,
      south: minLat,
      east: maxLon,
      west: minLon,
    );
  }
}
