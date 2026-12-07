import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/dto/place_visit_dto.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place_visit.dart';

void main() {
  PlaceVisit visit({
    String id = 'node/1',
    String? category = 'cafe',
    String? address = '1 Street',
  }) => PlaceVisit(
    placeId: id,
    name: 'Café',
    position: const LatLon(52.52, 13.405),
    category: category,
    address: address,
    countryCode: 'DE',
    visitedAt: DateTime.utc(2026, 5, 1, 9),
  );

  test('a visit round-trips through JSON', () {
    final PlaceVisit original = visit();
    final PlaceVisit? decoded = PlaceVisitDto.fromJson(
      PlaceVisitDto.toJson(original),
    );
    expect(decoded, isNotNull);
    expect(decoded!.placeId, original.placeId);
    expect(decoded.name, original.name);
    expect(decoded.position, original.position);
    expect(decoded.category, 'cafe');
    expect(decoded.address, '1 Street');
    expect(decoded.countryCode, 'DE');
    expect(decoded.visitedAt, original.visitedAt);
  });

  test('a list round-trips and keeps order', () {
    final List<PlaceVisit> visits = <PlaceVisit>[
      visit(id: 'a'),
      visit(id: 'b'),
    ];
    final List<PlaceVisit> decoded = PlaceVisitDto.decodeList(
      PlaceVisitDto.encodeList(visits),
    );
    expect(decoded.map((PlaceVisit v) => v.placeId), <String>['a', 'b']);
  });

  test('malformed entries are dropped, not thrown', () {
    expect(PlaceVisitDto.fromJson(null), isNull);
    expect(PlaceVisitDto.fromJson('nope'), isNull);
    expect(PlaceVisitDto.fromJson(<String, Object?>{}), isNull);
    expect(
      PlaceVisitDto.fromJson(<String, Object?>{'id': 'x', 'name': 'x'}),
      isNull,
    );
    expect(
      PlaceVisitDto.fromJson(<String, Object?>{
        'id': 'x',
        'name': 'x',
        'lat': 999,
        'lon': 13.4,
        'visitedAt': 1,
      }),
      isNull,
    );
    expect(
      PlaceVisitDto.fromJson(<String, Object?>{
        'id': 'x',
        'name': 'x',
        'lat': 52.5,
        'lon': 13.4,
        'visitedAt': 'not a number',
      }),
      isNull,
    );
  });

  test('oversized fields are bounded', () {
    final PlaceVisit? decoded = PlaceVisitDto.fromJson(<String, Object?>{
      'id': 'A' * 500,
      'name': 'B' * 500,
      'lat': 52.5,
      'lon': 13.4,
      'visitedAt': 1000,
      'address': 'C' * 500,
    });
    expect(decoded, isNotNull);
    expect(decoded!.placeId, hasLength(PlaceVisitDto.maxIdLength));
    expect(decoded.name, hasLength(PlaceVisitDto.maxNameLength));
    expect(decoded.address, hasLength(PlaceVisitDto.maxAddressLength));
  });

  test('a corrupt list decodes to empty', () {
    expect(PlaceVisitDto.decodeList(null), isEmpty);
    expect(PlaceVisitDto.decodeList('{ not json'), isEmpty);
    expect(PlaceVisitDto.decodeList('{"a":1}'), isEmpty);
  });
}
