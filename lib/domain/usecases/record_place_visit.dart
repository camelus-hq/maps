import '../entities/place.dart';
import '../entities/place_visit.dart';
import '../entities/review_place.dart';
import '../ports/place_visits_repository.dart';

/// Records a place the user arrived at, so a review can be offered on the next
/// launch.
///
/// Only a reviewable [Place] is stored (see [isReviewablePlace]): not the
/// device's own position, not a dropped pin and not a house/address. A place
/// the user has already reviewed (as far as we know locally) is skipped, so the
/// store never holds an entry that would immediately be dropped. Returns
/// whether a visit was recorded.
class RecordPlaceVisit {
  const RecordPlaceVisit(this._repository);

  final PlaceVisitsRepository _repository;

  Future<bool> call(Place place, {DateTime? at}) async {
    if (!isReviewablePlace(place)) {
      return false;
    }
    final String id = place.id.trim();
    final String key = ReviewPlace.keyFor(id);
    if (!ReviewPlace.isValidKey(key)) {
      return false;
    }
    final List<String> reviewed = await _repository.reviewedPlaceKeys();
    if (reviewed.contains(key)) {
      return false;
    }
    await _repository.recordVisit(
      PlaceVisit(
        placeId: id,
        name: place.name,
        position: place.position,
        category: place.category,
        address: place.address,
        countryCode: place.countryCode,
        visitedAt: at ?? DateTime.now(),
      ),
    );
    return true;
  }
}
