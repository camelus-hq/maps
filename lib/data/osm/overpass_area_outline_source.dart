import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/app_exception.dart';
import '../../core/utils/osm_ref.dart';
import '../../domain/entities/area_outline.dart';
import '../../domain/entities/lat_lon.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/place_kind.dart';
import '../../domain/ports/area_outline_source.dart';
import 'area_outline_assembler.dart';

/// [AreaOutlineSource] backed by the Overpass API (OpenStreetMap data).
///
/// Fetches the geometry of a selected area result by its OSM id. A boundary
/// relation comes back as its member ways (`out geom`), which
/// [AreaOutlineAssembler] stitches into rings and holes; a **street** is one
/// way of many, so every same-named way near the result is fetched too and the
/// connected run is drawn as a line. One element per call (a street a handful),
/// cached and spaced like [OverpassPlaceSource]; a slow or hostile response
/// degrades to a typed [AppException] and the caller keeps the coarse rectangle.
class OverpassAreaOutlineSource implements AreaOutlineSource {
  OverpassAreaOutlineSource({
    required this.client,
    this.baseUrl = defaultBaseUrl,
    this.userAgent = defaultUserAgent,
    this.minInterval = Duration.zero,
    this.timeout = const Duration(seconds: 20),
    this.maxCache = 64,
  });

  static const String defaultBaseUrl = 'https://overpass-api.de/api';

  /// Overpass' usage policy asks every caller to identify itself.
  static const String defaultUserAgent =
      'OpenMaps/0.1 (Flutter; OSM area outline)';

  final http.Client client;
  final String baseUrl;
  final String userAgent;

  /// Minimum gap between two requests (set to one second in the app).
  final Duration minInterval;

  final Duration timeout;

  /// How many outlines to remember (a miss is cached too — the cache is small
  /// because an outline can be hundreds of kilobytes).
  final int maxCache;

  final Map<String, AreaOutline?> _cache = <String, AreaOutline?>{};
  DateTime? _lastRequest;

  @override
  Future<AreaOutline?> outlineFor(Place place) async {
    final (String, int)? ref = _parse(place.id);
    if (ref == null) {
      // Not an OSM element (a Mapbox `place.…` id): the caller's coarse
      // rectangle is all we can offer.
      return null;
    }
    final String key = '${ref.$1}/${ref.$2}';
    if (_cache.containsKey(key)) {
      return _cache[key];
    }
    await _throttle();
    final Uri uri = Uri.parse('$baseUrl/interpreter');

    final http.Response response;
    try {
      response = await client
          .post(
            uri,
            headers: <String, String>{
              'User-Agent': userAgent,
              'Accept': 'application/json',
            },
            body: <String, String>{'data': _queryFor(ref, place)},
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const RequestTimeoutException(
        'Fetching this area boundary took too long',
      );
    } catch (error) {
      throw NetworkException(
        'Could not fetch this area boundary',
        cause: error,
      );
    }
    if (response.statusCode != 200) {
      throw NetworkException(
        'Could not fetch this area boundary (HTTP ${response.statusCode})',
      );
    }

    final AreaOutline? outline = _outline(response.body, ref, place);
    _remember(key, outline);
    return outline;
  }

  /// How far around the selected way to look for the rest of its street.
  static const int _streetRadiusMeters = 2500;

  /// Ceiling on the ways a street query may return.
  static const int _streetWayLimit = 400;

  /// The Overpass QL that fetches the element's geometry. [type] comes from a
  /// validated `OsmRef` (`node`/`way`/`relation`) and [id] is a positive
  /// integer, so interpolating them is safe.
  static String _query(String type, int id) =>
      '[out:json][timeout:25];$type($id);out geom;';

  /// The query for [place]: a street is one OSM way of many, so for a street
  /// result the query also pulls every way with the same `name` within
  /// [_streetRadiusMeters] of the result — the whole street, not one segment.
  static String _queryFor((String, int) ref, Place place) {
    final String? name = _escapeName(place.name);
    if (ref.$1 != 'way' || place.kind != PlaceKind.street || name == null) {
      return _query(ref.$1, ref.$2);
    }
    final LatLon at = place.bounds?.center ?? place.position;
    return '[out:json][timeout:25];'
        'way(${ref.$2});'
        'way(around:$_streetRadiusMeters,'
        '${at.latitude.toStringAsFixed(6)},${at.longitude.toStringAsFixed(6)})'
        '["name"="$name"];'
        'out geom $_streetWayLimit;';
  }

  /// A name usable in an Overpass QL string literal, or `null` when it is empty
  /// or too long. Backslashes and quotes are escaped so hostile text cannot
  /// break out of the literal.
  static String? _escapeName(String raw) {
    final String value = raw.trim();
    if (value.isEmpty || value.length > 120) {
      return null;
    }
    return value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
  }

  /// Dispatches to the street parser for a street's aggregated query, and to
  /// the generic parser otherwise.
  static AreaOutline? _outline(String body, (String, int) ref, Place place) {
    if (ref.$1 == 'way' &&
        place.kind == PlaceKind.street &&
        _escapeName(place.name) != null) {
      return _parseStreet(body, ref.$2);
    }
    return parse(body);
  }

  /// Decodes an Overpass body into its `elements` list, or `null` when the body
  /// is not an Overpass object. An Overpass error `remark` is a typed error.
  static List<Object?>? _elements(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const ValidationException(
        'The area boundary lookup returned invalid data',
      );
    }
    if (decoded is! Map<String, Object?>) {
      return null;
    }
    // Overpass answers an error object (`{"remark": …}`) with no elements.
    final Object? remark = decoded['remark'];
    if (remark is String && remark.trim().isNotEmpty) {
      final String message = remark.trim();
      throw NetworkException(
        'Overpass: '
        '${message.length > 200 ? message.substring(0, 200) : message}',
      );
    }
    final Object? elements = decoded['elements'];
    return elements is List<Object?> ? elements : null;
  }

  /// Parses the ways of a street query, keeping only the run connected to the
  /// selected way and drawing it as lines.
  static AreaOutline? _parseStreet(String body, int seedId) {
    final List<Object?>? elements = _elements(body);
    if (elements == null) {
      return null;
    }
    final Map<int, List<LatLon>> byId = <int, List<LatLon>>{};
    for (final Object? element in elements) {
      if (element is! Map<String, Object?> || element['type'] != 'way') {
        continue;
      }
      final Object? id = element['id'];
      final List<LatLon>? geometry = _geometry(element['geometry']);
      if (id is int && geometry != null) {
        byId[id] = geometry;
      }
    }
    if (byId.isEmpty) {
      return null;
    }
    final List<LatLon> seed = byId[seedId] ?? byId.values.first;
    final List<List<LatLon>> component =
        AreaOutlineAssembler.connectedComponent(seed, byId.values.toList());
    final List<List<LatLon>> ways = component.isEmpty
        ? <List<LatLon>>[seed]
        : component;
    final List<List<LatLon>> lines = AreaOutlineAssembler.lines(ways);
    return lines.isEmpty ? null : AreaOutline(lines: lines);
  }

  /// Parses an Overpass `out geom` body into an [AreaOutline], or `null` when
  /// nothing drawable is present. Every field is treated as hostile.
  static AreaOutline? parse(String body) {
    final List<Object?>? elements = _elements(body);
    if (elements == null) {
      return null;
    }

    final List<List<LatLon>> outer = <List<LatLon>>[];
    final List<List<LatLon>> inner = <List<LatLon>>[];
    for (final Object? element in elements) {
      if (element is! Map<String, Object?>) {
        continue;
      }
      switch (element['type']) {
        case 'way':
          final List<LatLon>? geometry = _geometry(element['geometry']);
          // A closed way (a park, a building) becomes an area inside the
          // assembler; an open one (a street) stays a line.
          if (geometry != null) {
            outer.add(geometry);
          }
        case 'relation':
          _collectMembers(element['members'], outer: outer, inner: inner);
        default:
          break;
      }
    }
    final AreaOutline outline = AreaOutlineAssembler.assemble(
      outer: outer,
      inner: inner,
    );
    return outline.isEmpty ? null : outline;
  }

  /// Splits a relation's members into `outer`/`inner` way geometries.
  static void _collectMembers(
    Object? members, {
    required List<List<LatLon>> outer,
    required List<List<LatLon>> inner,
  }) {
    if (members is! List<Object?>) {
      return;
    }
    for (final Object? member in members) {
      if (member is! Map<String, Object?>) {
        continue;
      }
      final List<LatLon>? geometry = _geometry(member['geometry']);
      if (geometry == null) {
        continue;
      }
      switch (member['role']) {
        case 'inner':
          inner.add(geometry);
        // A boundary member with no role (or an `outer` one) is part of the
        // enclosure; treat anything that is not `inner` as outer.
        default:
          outer.add(geometry);
      }
    }
  }

  /// A `geometry` array (`[{"lat":…,"lon":…}, …]`) as coordinates, or `null`
  /// when it has fewer than two usable vertices.
  static List<LatLon>? _geometry(Object? raw) {
    if (raw is! List<Object?>) {
      return null;
    }
    final List<LatLon> points = <LatLon>[];
    for (final Object? node in raw) {
      if (node is! Map<String, Object?>) {
        continue;
      }
      final LatLon? point = LatLon.tryParse(node['lat'], node['lon']);
      if (point != null) {
        points.add(point);
      }
    }
    return points.length >= 2 ? points : null;
  }

  Future<void> _throttle() async {
    final DateTime now = DateTime.now();
    final DateTime? last = _lastRequest;
    if (last != null && minInterval > Duration.zero) {
      final Duration wait = minInterval - now.difference(last);
      if (wait > Duration.zero) {
        await Future<void>.delayed(wait);
      }
    }
    _lastRequest = DateTime.now();
  }

  void _remember(String key, AreaOutline? outline) {
    _cache[key] = outline;
    while (_cache.length > maxCache) {
      _cache.remove(_cache.keys.first);
    }
  }

  /// Splits an OSM reference (`way/123`) into its type and id, or `null` when it
  /// is not a positive OSM element reference.
  static (String, int)? _parse(String raw) {
    final String value = raw.trim();
    if (!OsmRef.isRef(value)) {
      return null;
    }
    final int slash = value.indexOf('/');
    final String type = value.substring(0, slash).toLowerCase();
    final int? id = int.tryParse(value.substring(slash + 1));
    if (id == null || id <= 0) {
      return null;
    }
    return (type, id);
  }
}
