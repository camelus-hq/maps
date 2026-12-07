import '../../../domain/entities/place_visit.dart';
import '../../../domain/entities/review_place.dart';
import '../../../domain/ports/app_database.dart';
import '../../../domain/ports/place_visits_repository.dart';
import '../../dto/place_visit_dto.dart';
import 'app_database_values.dart';

/// [PlaceVisitsRepository] backed by the local [AppDatabase].
///
/// The pending visits live in one JSON value under `visits.pending`; the place
/// keys the user has reviewed live under `visits.reviewed` as a JSON string
/// list. Both are bounded, and both read back as empty from a missing or corrupt
/// value, so a hand-edited store can never crash the app or grow unbounded.
class DatabasePlaceVisitsRepository implements PlaceVisitsRepository {
  DatabasePlaceVisitsRepository({required this.database});

  final AppDatabase database;

  // Database keys.
  static const String pendingKey = 'visits.pending';
  static const String reviewedKey = 'visits.reviewed';

  /// Hard cap on stored pending visits (the newest are kept).
  static const int hardMaxVisits = 50;

  /// Hard cap on remembered reviewed place keys (the newest are kept).
  static const int hardMaxReviewed = 500;

  @override
  Future<List<PlaceVisit>> pendingVisits() async =>
      List<PlaceVisit>.unmodifiable(
        PlaceVisitDto.decodeList(await database.readSetting(pendingKey)),
      );

  @override
  Future<void> recordVisit(PlaceVisit visit) async {
    final List<PlaceVisit> current =
        PlaceVisitDto.decodeList(await database.readSetting(pendingKey))
            .toList()
          ..removeWhere(
            (PlaceVisit candidate) => candidate.placeId == visit.placeId,
          )
          ..insert(0, visit);
    if (current.length > hardMaxVisits) {
      current.removeRange(hardMaxVisits, current.length);
    }
    await database.writeSetting(pendingKey, PlaceVisitDto.encodeList(current));
  }

  @override
  Future<void> removePendingVisit(String placeKey) async {
    final String key = placeKey.trim();
    final List<PlaceVisit> current =
        PlaceVisitDto.decodeList(await database.readSetting(pendingKey))
            .where((PlaceVisit visit) => visit.placeKey != key)
            .toList(growable: false);
    if (current.isEmpty) {
      await database.deleteSetting(pendingKey);
      return;
    }
    await database.writeSetting(pendingKey, PlaceVisitDto.encodeList(current));
  }

  @override
  Future<void> clearPendingVisits() => database.deleteSetting(pendingKey);

  @override
  Future<List<String>> reviewedPlaceKeys() async => List<String>.unmodifiable(
    await database.readStringList(reviewedKey) ?? const <String>[],
  );

  @override
  Future<void> markReviewed(String placeKey) async {
    final String key = placeKey.trim();
    if (!ReviewPlace.isValidKey(key)) {
      return;
    }
    final List<String> current =
        (await database.readStringList(reviewedKey) ?? const <String>[])
            .where((String candidate) => candidate != key)
            .toList()
          ..insert(0, key);
    if (current.length > hardMaxReviewed) {
      current.removeRange(hardMaxReviewed, current.length);
    }
    await database.writeStringList(reviewedKey, current);
    // A reviewed place should never be offered again, so drop any pending entry.
    await removePendingVisit(key);
  }

  @override
  Future<void> clearReviewedPlaceKeys() => database.deleteSetting(reviewedKey);
}
