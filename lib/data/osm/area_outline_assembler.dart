import '../../domain/entities/area_outline.dart';
import '../../domain/entities/lat_lon.dart';

/// Turns the raw line segments of an OpenStreetMap boundary or street into
/// drawable [AreaOutline] geometry.
///
/// Overpass returns a boundary relation as an unordered bag of member ways
/// (`outer` and `inner`); each way is a fragment of a ring. This assembles the
/// fragments into closed rings, uses the `inner` rings as holes in the `outer`
/// ones, and leaves any fragment that does not close as an open line (a street,
/// or a boundary the provider published incompletely).
///
/// Pure Dart and hostile-safe: it is given plain coordinates, bounds every
/// collection, and never throws — unstitchable input simply yields lines.
abstract final class AreaOutlineAssembler {
  /// Two vertices are the same OSM node when they agree to this many degrees
  /// (~1 cm). Overpass prints a shared node's coordinates identically in every
  /// way that uses it, so this only absorbs representation noise.
  static const double _tolerance = 1e-7;

  /// Ceiling on input fragments, so a hostile or pathological relation cannot
  /// make the O(n²) stitch run away.
  static const int maxSegments = 4000;

  /// Ceiling on the vertices drawn per ring, so a country-sized boundary does
  /// not ship megabytes of geometry to the map. Longer rings are decimated.
  static const int maxRingPoints = 8000;

  /// Assembles a boundary from its member ways.
  ///
  /// [outer] and [inner] are the member geometries by role; [extraLines] are
  /// standalone lines (a street way) appended to the result as-is.
  static AreaOutline assemble({
    List<List<LatLon>> outer = const <List<LatLon>>[],
    List<List<LatLon>> inner = const <List<LatLon>>[],
    List<List<LatLon>> extraLines = const <List<LatLon>>[],
  }) {
    final List<List<LatLon>> outerRings = <List<LatLon>>[];
    final List<List<LatLon>> outerLines = <List<LatLon>>[];
    _stitch(outer, rings: outerRings, lines: outerLines);
    final List<List<LatLon>> innerRings = <List<LatLon>>[];
    final List<List<LatLon>> innerLines = <List<LatLon>>[];
    _stitch(inner, rings: innerRings, lines: innerLines);

    final List<AreaPolygon> areas = <AreaPolygon>[
      for (final List<LatLon> ring in outerRings)
        AreaPolygon(outer: ring, holes: _holesFor(ring, innerRings)),
    ];
    return AreaOutline(
      areas: areas,
      // An `inner` fragment that did not close cannot be a hole; draw it so the
      // geometry the provider gave us still shows, and append the standalone
      // lines (a street).
      lines: <List<LatLon>>[
        ...outerLines,
        ...innerLines,
        for (final List<LatLon> line in extraLines)
          if (line.length >= 2) line,
      ],
    );
  }

  /// Chains [segments] into closed rings and open lines.
  ///
  /// A fragment is joined to the current chain when their endpoints coincide
  /// (either orientation); a chain whose ends meet becomes a ring, any other
  /// leftover becomes a line.
  static void _stitch(
    List<List<LatLon>> segments, {
    required List<List<LatLon>> rings,
    required List<List<LatLon>> lines,
    int budget = maxSegments,
  }) {
    final List<List<LatLon>> pending = <List<LatLon>>[];
    for (final List<LatLon> segment in segments) {
      if (pending.length >= budget) {
        break;
      }
      if (segment.length >= 2) {
        pending.add(List<LatLon>.of(segment));
      }
    }
    while (pending.isNotEmpty) {
      List<LatLon> chain = pending.removeLast();
      bool extended = true;
      while (extended) {
        extended = false;
        for (int i = 0; i < pending.length; i++) {
          final List<LatLon> candidate = pending[i];
          final LatLon chainStart = chain.first;
          final LatLon chainEnd = chain.last;
          final LatLon candStart = candidate.first;
          final LatLon candEnd = candidate.last;
          if (_same(chainEnd, candStart)) {
            chain = <LatLon>[...chain, ...candidate.skip(1)];
          } else if (_same(chainEnd, candEnd)) {
            chain = <LatLon>[...chain, ...candidate.reversed.skip(1)];
          } else if (_same(chainStart, candEnd)) {
            chain = <LatLon>[...candidate, ...chain.skip(1)];
          } else if (_same(chainStart, candStart)) {
            chain = <LatLon>[...candidate.reversed, ...chain.skip(1)];
          } else {
            continue;
          }
          pending.removeAt(i);
          extended = true;
          break;
        }
      }
      final List<LatLon> decimated = _decimate(chain);
      if (decimated.length >= 4 && _same(decimated.first, decimated.last)) {
        rings.add(decimated);
      } else if (decimated.length >= 2) {
        lines.add(decimated);
      }
    }
  }

  /// The `inner` rings that fall inside [outer], in order.
  static List<List<LatLon>> _holesFor(
    List<LatLon> outer,
    List<List<LatLon>> innerRings,
  ) {
    final List<List<LatLon>> holes = <List<LatLon>>[];
    for (final List<LatLon> hole in innerRings) {
      if (hole.isEmpty) {
        continue;
      }
      if (_contains(outer, hole.first)) {
        holes.add(hole);
      }
    }
    return holes;
  }

  /// Whether [point] lies inside the closed [ring] (ray casting).
  static bool _contains(List<LatLon> ring, LatLon point) {
    bool inside = false;
    for (int i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final double yi = ring[i].latitude;
      final double yj = ring[j].latitude;
      final double xi = ring[i].longitude;
      final double xj = ring[j].longitude;
      final bool crosses =
          (yi > point.latitude) != (yj > point.latitude) &&
          point.longitude < (xj - xi) * (point.latitude - yi) / (yj - yi) + xi;
      if (crosses) {
        inside = !inside;
      }
    }
    return inside;
  }

  /// Reduces [ring] to at most [maxRingPoints] vertices by keeping every nth
  /// point, preserving the first and last so closure and orientation survive.
  static List<LatLon> _decimate(List<LatLon> ring) {
    if (ring.length <= maxRingPoints) {
      return ring;
    }
    final int step = (ring.length / maxRingPoints).ceil();
    final List<LatLon> out = <LatLon>[];
    for (int i = 0; i < ring.length; i += step) {
      out.add(ring[i]);
    }
    final LatLon last = ring.last;
    if (!_same(out.last, last)) {
      out.add(last);
    }
    return out;
  }

  static bool _same(LatLon a, LatLon b) =>
      (a.latitude - b.latitude).abs() <= _tolerance &&
      (a.longitude - b.longitude).abs() <= _tolerance;

  /// The [ways] that form one connected run with the [seed] way — the fragments
  /// whose endpoints (transitively) touch the seed's.
  ///
  /// A street's name can be shared by a disconnected street elsewhere in the
  /// search radius, so a name-filtered Overpass result is narrowed here to the
  /// run the user actually selected. The seed itself is returned when it is
  /// among [ways]; an empty list means nothing (not even the seed) connected.
  static List<List<LatLon>> connectedComponent(
    List<LatLon> seed,
    List<List<LatLon>> ways, {
    int budget = maxSegments,
  }) {
    if (seed.length < 2) {
      return const <List<LatLon>>[];
    }
    final List<List<LatLon>> pending = <List<LatLon>>[];
    for (final List<LatLon> way in ways) {
      if (pending.length >= budget) {
        break;
      }
      if (way.length >= 2) {
        pending.add(List<LatLon>.of(way));
      }
    }
    final List<List<LatLon>> component = <List<LatLon>>[];
    final List<LatLon> ends = <LatLon>[seed.first, seed.last];
    bool grew = true;
    while (grew) {
      grew = false;
      for (int i = pending.length - 1; i >= 0; i--) {
        final List<LatLon> way = pending[i];
        if (_touches(ends, way)) {
          component.add(way);
          ends
            ..add(way.first)
            ..add(way.last);
          pending.removeAt(i);
          grew = true;
        }
      }
    }
    return component;
  }

  static bool _touches(List<LatLon> ends, List<LatLon> way) {
    for (final LatLon end in ends) {
      if (_same(end, way.first) || _same(end, way.last)) {
        return true;
      }
    }
    return false;
  }

  /// Chains [segments] into polylines without treating a closed chain as a
  /// filled ring — used for a street, which is stroked as a line (a plaza whose
  /// two carriageways meet is still one continuous stroke).
  static List<List<LatLon>> lines(
    List<List<LatLon>> segments, {
    int budget = maxSegments,
  }) {
    final List<List<LatLon>> rings = <List<LatLon>>[];
    final List<List<LatLon>> chains = <List<LatLon>>[];
    _stitch(segments, rings: rings, lines: chains, budget: budget);
    return <List<LatLon>>[...rings, ...chains];
  }
}
