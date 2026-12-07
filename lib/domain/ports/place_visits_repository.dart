import '../entities/place_visit.dart';

/// Local persistence for places the user successfully navigated to (so a review
/// can be offered on the next launch) and for the place keys the user has
/// already reviewed.
///
/// Implemented over the local `AppDatabase` in `data/local/database/`. Local
/// only: nothing here is uploaded, and a corrupt value reads back as empty
/// rather than throwing (`AGENTS.md` §Never crash).
abstract interface class PlaceVisitsRepository {
  /// The pending visits, newest first.
  Future<List<PlaceVisit>> pendingVisits();

  /// Records [visit] at the top of the list (de-duplicated by place id) and
  /// drops the oldest beyond the store's cap.
  Future<void> recordVisit(PlaceVisit visit);

  /// Removes any pending visit for [placeKey].
  Future<void> removePendingVisit(String placeKey);

  /// Removes every pending visit.
  Future<void> clearPendingVisits();

  /// The place keys the user has already reviewed, newest first.
  Future<List<String>> reviewedPlaceKeys();

  /// Remembers [placeKey] as reviewed and drops any pending visit for it, so a
  /// place the user has reviewed is never offered again. A key outside our
  /// namespace is ignored.
  Future<void> markReviewed(String placeKey);

  /// Forgets every locally recorded reviewed place key.
  Future<void> clearReviewedPlaceKeys();
}
