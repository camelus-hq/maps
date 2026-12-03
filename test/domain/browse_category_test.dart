import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/core/errors/result.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/ports/search_service.dart';
import 'package:openmaps/domain/usecases/browse_category.dart';

/// Answers each `nearbyCategory` call from a fixed script (a list of results,
/// or an [AppException] to throw) and records the bounds it was asked to search.
class _ScriptedSearch implements SearchService {
  _ScriptedSearch(this._script);

  final List<Object> _script;
  final List<LatLonBounds> calls = <LatLonBounds>[];

  @override
  Future<List<Place>> search(
    String query, {
    LatLon? proximity,
    LatLonBounds? bounds,
  }) async => const <Place>[];

  @override
  Future<List<Place>> nearbyCategory(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
    int limit = 10,
  }) async {
    calls.add(bounds!);
    final Object step = _script.isEmpty
        ? const <Place>[]
        : _script[math.min(calls.length - 1, _script.length - 1)];
    if (step is AppException) {
      throw step;
    }
    return step is List<Place> ? step : const <Place>[];
  }
}

Place _place(String id, double lat, double lon) =>
    Place(id: id, name: id, position: LatLon(lat, lon));

/// The radius (metres) of a [LatLonBounds.around] box, recovered from its
/// north/south span.
double _radiusOf(LatLonBounds bounds) =>
    (bounds.north - bounds.south) * 111320 / 2;

void main() {
  group('BrowseCategory', () {
    test(
      'centres the first pass a kilometre around the browse centre',
      () async {
        final _ScriptedSearch search = _ScriptedSearch(<Object>[
          <Place>[
            _place('a', 52.5, 13.5),
            _place('b', 52.5, 13.5),
            _place('c', 52.5, 13.5),
          ],
        ]);
        final Result<List<Place>> result = await BrowseCategory(search)(
          'cafe',
          proximity: const LatLon(52.4, 13.4),
          bounds: const LatLonBounds(north: 53, south: 52, east: 14, west: 13),
        );

        expect(result.isOk, isTrue);
        expect(search.calls, hasLength(1));
        final LatLonBounds first = search.calls.first;
        // The map viewport wins over the user's location as the centre.
        expect(first.center.latitude, closeTo(52.5, 1e-9));
        expect(first.center.longitude, closeTo(13.5, 1e-9));
        expect(
          _radiusOf(first),
          closeTo(BrowseCategory.initialRadiusMeters, 1),
        );
      },
    );

    test('widens the search until it has at least three results', () async {
      final _ScriptedSearch search = _ScriptedSearch(<Object>[
        const <Place>[],
        <Place>[
          _place('a', 52.5, 13.5),
          _place('b', 52.5, 13.5),
          _place('c', 52.5, 13.5),
        ],
      ]);
      final Result<List<Place>> result = await BrowseCategory(search)(
        'cafe',
        proximity: const LatLon(52.5, 13.5),
      );

      expect(search.calls, hasLength(2));
      expect(_radiusOf(search.calls[0]), closeTo(1000, 1));
      expect(_radiusOf(search.calls[1]), closeTo(5000, 1));
      expect(result.valueOrNull, hasLength(3));
    });

    test('stops at the 250 km ceiling and keeps what it found', () async {
      final _ScriptedSearch search = _ScriptedSearch(<Object>[
        <Place>[_place('a', 52.5, 13.5)],
        <Place>[_place('a', 52.5, 13.5), _place('b', 52.9, 13.9)],
      ]);
      final Result<List<Place>> result = await BrowseCategory(search)(
        'cafe',
        proximity: const LatLon(52.5, 13.5),
      );

      expect(search.calls, hasLength(BrowseCategory.radiusLadderMeters.length));
      expect(
        _radiusOf(search.calls.last),
        closeTo(BrowseCategory.maxRadiusMeters, 1),
      );
      // Fewer than three existed; the best pass is still returned.
      expect(result.valueOrNull, hasLength(2));
    });

    test('keeps narrower results when a wider pass fails', () async {
      final _ScriptedSearch search = _ScriptedSearch(<Object>[
        <Place>[_place('a', 52.5, 13.5)],
        const NetworkException('wider pass timed out'),
      ]);
      final Result<List<Place>> result = await BrowseCategory(search)(
        'cafe',
        proximity: const LatLon(52.5, 13.5),
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull, hasLength(1));
      expect(search.calls, hasLength(2));
    });

    test(
      'surfaces an error when the first pass fails with nothing found',
      () async {
        final _ScriptedSearch search = _ScriptedSearch(<Object>[
          const NetworkException('offline'),
        ]);
        final Result<List<Place>> result = await BrowseCategory(search)(
          'cafe',
          proximity: const LatLon(52.5, 13.5),
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<NetworkException>());
      },
    );

    test('rejects an empty category', () async {
      final result = await BrowseCategory(_ScriptedSearch(<Object>[]))(
        ' ',
        proximity: const LatLon(52.5, 13.5),
      );
      expect(result.isErr, isTrue);
    });

    test('centres on the location when there is no viewport', () async {
      final _ScriptedSearch search = _ScriptedSearch(<Object>[
        <Place>[
          _place('a', 52.5, 13.5),
          _place('b', 52.5, 13.5),
          _place('c', 52.5, 13.5),
        ],
      ]);
      await BrowseCategory(search)('cafe', proximity: const LatLon(52.5, 13.5));
      expect(search.calls.first.center.latitude, closeTo(52.5, 1e-9));
      expect(
        _radiusOf(search.calls.first),
        closeTo(BrowseCategory.initialRadiusMeters, 1),
      );
      // Sanity: the box is circular on the ground (the longitude half-span is
      // widened by 1/cos(latitude)).
      final LatLonBounds box = search.calls.first;
      final double lonSpan =
          (box.east - box.west) * 111320 * math.cos(52.5 * math.pi / 180).abs();
      expect(lonSpan, closeTo(2 * BrowseCategory.initialRadiusMeters, 2));
    });
  });
}
