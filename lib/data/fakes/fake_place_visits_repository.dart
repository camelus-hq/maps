import '../../domain/entities/place_visit.dart';
import '../../domain/entities/review_place.dart';
import '../../domain/ports/place_visits_repository.dart';

/// In-memory [PlaceVisitsRepository] for tests and keyless runs.
class FakePlaceVisitsRepository implements PlaceVisitsRepository {
  /// Hard caps, matching the database adapter.
  static const int hardMaxVisits = 50;
  static const int hardMaxReviewed = 500;

  final List<PlaceVisit> _pending = <PlaceVisit>[];
  final List<String> _reviewed = <String>[];

  @override
  Future<List<PlaceVisit>> pendingVisits() async =>
      List<PlaceVisit>.unmodifiable(_pending);

  @override
  Future<void> recordVisit(PlaceVisit visit) async {
    _pending
      ..removeWhere(
        (PlaceVisit candidate) => candidate.placeId == visit.placeId,
      )
      ..insert(0, visit);
    if (_pending.length > hardMaxVisits) {
      _pending.removeRange(hardMaxVisits, _pending.length);
    }
  }

  @override
  Future<void> removePendingVisit(String placeKey) async {
    final String key = placeKey.trim();
    _pending.removeWhere((PlaceVisit visit) => visit.placeKey == key);
  }

  @override
  Future<void> clearPendingVisits() async => _pending.clear();

  @override
  Future<List<String>> reviewedPlaceKeys() async =>
      List<String>.unmodifiable(_reviewed);

  @override
  Future<void> markReviewed(String placeKey) async {
    final String key = placeKey.trim();
    if (!ReviewPlace.isValidKey(key)) {
      return;
    }
    _reviewed
      ..removeWhere((String candidate) => candidate == key)
      ..insert(0, key);
    if (_reviewed.length > hardMaxReviewed) {
      _reviewed.removeRange(hardMaxReviewed, _reviewed.length);
    }
    await removePendingVisit(key);
  }

  @override
  Future<void> clearReviewedPlaceKeys() async => _reviewed.clear();
}
