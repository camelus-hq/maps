import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/osm/overpass_area_outline_source.dart';
import 'package:openmaps/domain/entities/area_outline.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/place_kind.dart';

/// The boundary lookup must parse Overpass' `out geom` payload into drawable
/// rings/lines, and treat every byte of it as hostile.
void main() {
  OverpassAreaOutlineSource source(
    Future<http.Response> Function(http.Request request) handler, {
    void Function(http.Request request)? onRequest,
  }) {
    return OverpassAreaOutlineSource(
      client: MockClient((http.Request request) {
        onRequest?.call(request);
        return handler(request);
      }),
      baseUrl: 'https://overpass.test/api',
    );
  }

  String body(List<Object?> elements) =>
      jsonEncode(<String, Object?>{'version': 0.6, 'elements': elements});

  Place place(String id) =>
      Place(id: id, name: 'Berlin', position: const LatLon(52.52, 13.405));

  Place street(String id, String name, double lat, double lon) => Place(
    id: id,
    name: name,
    position: LatLon(lat, lon),
    kind: PlaceKind.street,
    bounds: LatLonBounds(
      north: lat + 0.01,
      south: lat - 0.01,
      east: lon + 0.01,
      west: lon - 0.01,
    ),
  );

  /// A way element whose geometry is a list of `[lat, lon]` pairs.
  Map<String, Object?> makeWay(int id, List<List<double>> coordinates) =>
      <String, Object?>{
        'type': 'way',
        'id': id,
        'geometry': <Object?>[
          for (final List<double> point in coordinates)
            <String, Object?>{'lat': point[0], 'lon': point[1]},
        ],
      };

  test('stitches a relation\'s outer members into one ring', () async {
    late http.Request captured;
    final OverpassAreaOutlineSource service = source((
      http.Request request,
    ) async {
      captured = request;
      return http.Response(
        body(<Object?>[
          <String, Object?>{
            'type': 'relation',
            'id': 62422,
            'tags': <String, Object?>{
              'name': 'Berlin',
              'boundary': 'administrative',
            },
            'members': <Object?>[
              <String, Object?>{
                'type': 'way',
                'ref': 1,
                'role': 'outer',
                'geometry': <Object?>[
                  <String, Object?>{'lat': 0, 'lon': 0},
                  <String, Object?>{'lat': 0, 'lon': 10},
                  <String, Object?>{'lat': 10, 'lon': 10},
                ],
              },
              <String, Object?>{
                'type': 'way',
                'ref': 2,
                'role': 'outer',
                'geometry': <Object?>[
                  <String, Object?>{'lat': 10, 'lon': 10},
                  <String, Object?>{'lat': 10, 'lon': 0},
                  <String, Object?>{'lat': 0, 'lon': 0},
                ],
              },
              <String, Object?>{
                'type': 'node',
                'ref': 3,
                'role': 'admin_centre',
                'lat': 5,
                'lon': 5,
              },
            ],
          },
        ]),
        200,
      );
    });

    final AreaOutline? outline = await service.outlineFor(
      place('relation/62422'),
    );

    expect(outline, isNotNull);
    expect(outline!.areas, hasLength(1));
    expect(outline.areas.first.isDrawable, isTrue);
    expect(captured.method, 'POST');
    final String query = captured.bodyFields['data'] ?? '';
    expect(query, contains('relation(62422)'));
    expect(query, contains('out geom'));
  });

  test('a relation with an inner member keeps it as a hole', () async {
    final OverpassAreaOutlineSource service = source(
      (http.Request _) async => http.Response(
        body(<Object?>[
          <String, Object?>{
            'type': 'relation',
            'id': 1,
            'members': <Object?>[
              <String, Object?>{
                'type': 'way',
                'role': 'outer',
                'geometry': <Object?>[
                  <String, Object?>{'lat': 0, 'lon': 0},
                  <String, Object?>{'lat': 0, 'lon': 10},
                  <String, Object?>{'lat': 10, 'lon': 10},
                  <String, Object?>{'lat': 10, 'lon': 0},
                  <String, Object?>{'lat': 0, 'lon': 0},
                ],
              },
              <String, Object?>{
                'type': 'way',
                'role': 'inner',
                'geometry': <Object?>[
                  <String, Object?>{'lat': 2, 'lon': 2},
                  <String, Object?>{'lat': 2, 'lon': 4},
                  <String, Object?>{'lat': 4, 'lon': 4},
                  <String, Object?>{'lat': 4, 'lon': 2},
                  <String, Object?>{'lat': 2, 'lon': 2},
                ],
              },
            ],
          },
        ]),
        200,
      ),
    );

    final AreaOutline? outline = await service.outlineFor(place('relation/1'));
    expect(outline!.areas.single.holes, hasLength(1));
  });

  test('a way (a street) becomes a line', () async {
    final OverpassAreaOutlineSource service = source(
      (http.Request _) async => http.Response(
        body(<Object?>[
          <String, Object?>{
            'type': 'way',
            'id': 1125871007,
            'tags': <String, Object?>{'name': 'Unter den Linden'},
            'geometry': <Object?>[
              <String, Object?>{'lat': 52.516414, 'lon': 13.3819151},
              <String, Object?>{'lat': 52.5164475, 'lon': 13.3824163},
              <String, Object?>{'lat': 52.5164824, 'lon': 13.3829402},
            ],
          },
        ]),
        200,
      ),
    );

    final AreaOutline? outline = await service.outlineFor(
      place('way/1125871007'),
    );
    expect(outline!.areas, isEmpty);
    expect(outline.lines, hasLength(1));
    expect(outline.lines.single, hasLength(3));
  });

  test('a street query also pulls same-named ways around it', () async {
    late http.Request captured;
    final OverpassAreaOutlineSource service = source((
      http.Request request,
    ) async {
      captured = request;
      return http.Response(body(<Object?>[]), 200);
    });

    await service.outlineFor(
      street('way/100', 'Stuttgarter Platz', 52.5052415, 13.3016854),
    );

    final String query = captured.bodyFields['data'] ?? '';
    expect(query, contains('way(100)'));
    expect(query, contains('["name"="Stuttgarter Platz"]'));
    expect(query, contains('around:'));
    expect(query, contains('out geom'));
  });

  test(
    'a street chains its connected segments, dropping a look-alike',
    () async {
      final OverpassAreaOutlineSource service = source(
        (http.Request _) async => http.Response(
          body(<Object?>[
            makeWay(100, <List<double>>[
              <double>[0, 0],
              <double>[0, 1],
            ]),
            // Shares (0,1) with the seed: part of the same street.
            makeWay(101, <List<double>>[
              <double>[0, 1],
              <double>[0, 2],
            ]),
            // Same name but far away and unconnected: dropped.
            makeWay(900, <List<double>>[
              <double>[10, 10],
              <double>[10, 11],
            ]),
          ]),
          200,
        ),
      );

      final AreaOutline? outline = await service.outlineFor(
        street('way/100', 'Hauptstraße', 0, 0),
      );

      expect(outline!.areas, isEmpty);
      expect(outline.lines, hasLength(1));
      expect(outline.lines.single, hasLength(3));
      expect(
        outline.lines.single.any((LatLon p) => p.longitude == 10),
        isFalse,
      );
    },
  );

  test('escapes a hostile street name', () async {
    late http.Request captured;
    final OverpassAreaOutlineSource service = source((http.Request request) {
      captured = request;
      return Future<http.Response>.value(http.Response(body(<Object?>[]), 200));
    });

    await service.outlineFor(street('way/1', 'He said "hi" \\ bye', 0, 0));

    final String query = captured.bodyFields['data'] ?? '';
    expect(query, contains(r'["name"="He said \"hi\" \\ bye"]'));
  });

  test('a non-street way keeps the plain single-way query', () async {
    late http.Request captured;
    final OverpassAreaOutlineSource service = source((http.Request request) {
      captured = request;
      return Future<http.Response>.value(http.Response(body(<Object?>[]), 200));
    });

    await service.outlineFor(place('way/5'));

    final String query = captured.bodyFields['data'] ?? '';
    expect(query, '[out:json][timeout:25];way(5);out geom;');
  });

  test('a non-OSM result id is null without touching the network', () async {
    final OverpassAreaOutlineSource service = source((http.Request _) async {
      fail('must not call the network for a non-OSM id');
    });
    expect(await service.outlineFor(place('place.123')), isNull);
    expect(await service.outlineFor(place('node/0')), isNull);
    expect(await service.outlineFor(place('')), isNull);
  });

  test('an empty result is null, not an error', () async {
    final OverpassAreaOutlineSource service = source(
      (http.Request _) async => http.Response(body(<Object?>[]), 200),
    );
    expect(await service.outlineFor(place('relation/1')), isNull);
  });

  test('hostile and failed responses are typed errors', () async {
    final OverpassAreaOutlineSource broken = source(
      (http.Request _) async => http.Response('not json', 200),
    );
    await expectLater(
      broken.outlineFor(place('relation/1')),
      throwsA(isA<ValidationException>()),
    );

    final OverpassAreaOutlineSource failing = source(
      (http.Request _) async => http.Response('nope', 500),
    );
    await expectLater(
      failing.outlineFor(place('relation/1')),
      throwsA(isA<NetworkException>()),
    );

    final OverpassAreaOutlineSource remark = source(
      (http.Request _) async => http.Response(
        '{"version":0.6,"remark":"runtime error: Query timed out"}',
        200,
      ),
    );
    await expectLater(
      remark.outlineFor(place('relation/1')),
      throwsA(isA<NetworkException>()),
    );
  });

  test('caches an outline', () async {
    int calls = 0;
    final OverpassAreaOutlineSource service = source((http.Request _) async {
      calls++;
      return http.Response(
        body(<Object?>[
          <String, Object?>{
            'type': 'way',
            'id': 1,
            'geometry': <Object?>[
              <String, Object?>{'lat': 0, 'lon': 0},
              <String, Object?>{'lat': 1, 'lon': 1},
            ],
          },
        ]),
        200,
      );
    });
    await service.outlineFor(place('way/1'));
    await service.outlineFor(place('way/1'));
    expect(calls, 1);
  });

  test('ignores malformed geometry without throwing', () async {
    final OverpassAreaOutlineSource service = source(
      (http.Request _) async => http.Response(
        body(<Object?>[
          <String, Object?>{
            'type': 'way',
            'id': 1,
            'geometry': <Object?>[
              <String, Object?>{'lat': 'x', 'lon': 'y'},
              <String, Object?>{'lat': 0, 'lon': 0},
            ],
          },
          <String, Object?>{'type': 'way', 'id': 2, 'geometry': 'nope'},
          <String, Object?>{'type': 'relation', 'members': 'nope'},
        ]),
        200,
      ),
    );
    expect(await service.outlineFor(place('way/1')), isNull);
  });

  test('sends a descriptive User-Agent', () async {
    String? userAgent;
    final OverpassAreaOutlineSource service = source((
      http.Request request,
    ) async {
      userAgent = request.headers['User-Agent'];
      return http.Response(body(<Object?>[]), 200);
    });
    await service.outlineFor(place('relation/1'));
    expect(userAgent, OverpassAreaOutlineSource.defaultUserAgent);
  });
}
