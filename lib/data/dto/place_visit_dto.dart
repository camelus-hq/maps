import 'dart:convert';

import '../../domain/entities/lat_lon.dart';
import '../../domain/entities/place_visit.dart';

/// Lenient JSON codec for persisting pending place visits in the local
/// database.
///
/// Hostile input is dropped rather than thrown: a malformed entry, a bad id or
/// a coordinate outside the valid range is skipped (AGENTS.md §Never crash). The
/// store is also capped, so a corrupt or hand-edited value can never grow
/// unbounded.
abstract final class PlaceVisitDto {
  /// Cap on a stored id's length (the review-key namespace keeps us safe too).
  static const int maxIdLength = 256;

  /// Cap on a stored name's length.
  static const int maxNameLength = 120;

  /// Cap on an address's length.
  static const int maxAddressLength = 300;

  static Map<String, Object?> toJson(PlaceVisit visit) => <String, Object?>{
    'id': visit.placeId,
    'name': visit.name,
    'lat': visit.position.latitude,
    'lon': visit.position.longitude,
    'visitedAt': visit.visitedAt.toUtc().millisecondsSinceEpoch,
    if (visit.category != null) 'category': visit.category,
    if (visit.address != null) 'address': visit.address,
    if (visit.countryCode != null) 'country': visit.countryCode,
  };

  /// Decodes one stored visit, or `null` when it is malformed.
  static PlaceVisit? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final String? id = _text(raw['id'], maxIdLength);
    if (id == null) {
      return null;
    }
    final LatLon? position = LatLon.tryParse(raw['lat'], raw['lon']);
    if (position == null) {
      return null;
    }
    final String? name = _text(raw['name'], maxNameLength);
    if (name == null) {
      return null;
    }
    final DateTime? visitedAt = _time(raw['visitedAt']);
    if (visitedAt == null) {
      return null;
    }
    return PlaceVisit(
      placeId: id,
      name: name,
      position: position,
      visitedAt: visitedAt,
      category: _text(raw['category'], maxNameLength),
      address: _text(raw['address'], maxAddressLength),
      countryCode: _text(raw['country'], 2),
    );
  }

  static String encodeList(List<PlaceVisit> visits) =>
      jsonEncode(visits.map(toJson).toList(growable: false));

  static List<PlaceVisit> decodeList(String? json) {
    if (json == null || json.isEmpty) {
      return const <PlaceVisit>[];
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      return const <PlaceVisit>[];
    }
    if (decoded is! List<Object?>) {
      return const <PlaceVisit>[];
    }
    final List<PlaceVisit> visits = <PlaceVisit>[];
    for (final Object? item in decoded) {
      final PlaceVisit? visit = fromJson(item);
      if (visit != null) {
        visits.add(visit);
      }
    }
    return visits;
  }

  static String? _text(Object? raw, int maxLength) {
    if (raw is! String) {
      return null;
    }
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed.length > maxLength
        ? trimmed.substring(0, maxLength)
        : trimmed;
  }

  static DateTime? _time(Object? raw) {
    final int? millis = switch (raw) {
      final int value => value,
      final double value => value.isFinite ? value.toInt() : null,
      _ => null,
    };
    if (millis == null) {
      return null;
    }
    try {
      return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
    } on ArgumentError {
      return null;
    }
  }
}
