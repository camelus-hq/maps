import 'lat_lon.dart';
import 'place.dart';
import 'review_place.dart';

/// A place the user successfully navigated to, remembered locally so the app can
/// offer a "Write a review" prompt on the next launch.
///
/// Only places that make sense to review are recorded (see [isReviewablePlace]);
/// the entry carries just enough of the [Place] to reopen the composer without
/// another lookup. Local only — a visit never leaves the device.
class PlaceVisit {
  const PlaceVisit({
    required this.placeId,
    required this.name,
    required this.position,
    required this.visitedAt,
    this.category,
    this.address,
    this.countryCode,
  });

  /// The navigated-to place's id (`node/123`, `poi.456`, …).
  final String placeId;

  final String name;
  final LatLon position;
  final String? category;
  final String? address;
  final String? countryCode;

  /// When the arrival happened (wall clock).
  final DateTime visitedAt;

  /// The review place key this visit maps to (see [ReviewPlace]).
  String get placeKey => ReviewPlace.keyFor(placeId);

  /// Rebuilds the [Place] the review composer opens for.
  Place toPlace() => Place(
    id: placeId,
    name: name,
    position: position,
    category: category,
    address: address,
    countryCode: countryCode,
  );

  @override
  String toString() => 'PlaceVisit($placeId, $name, $visitedAt)';
}

/// Categories that describe an address, a house, a road or an administrative
/// area — the places a review prompt makes no sense for. A business/POI carries
/// its own category (`cafe`, `grocery`, `fast food`, …), which is how the app
/// already tells a POI from an ordinary result (see `place_result_icon.dart`).
const Set<String> _nonPoiCategories = <String>{
  // Addresses / buildings / land.
  'house',
  'houses',
  'apartments',
  'dormitory',
  'detached',
  'terrace',
  'semidetached house',
  'building',
  'yes',
  'address',
  'premises',
  // Roads and paths.
  'street',
  'road',
  'residential',
  'unclassified',
  'living street',
  'pedestrian',
  'footway',
  'path',
  'service',
  'track',
  'motorway',
  'trunk',
  'primary',
  'secondary',
  'tertiary',
  'highway',
  // Administrative / geographic areas.
  'place',
  'locality',
  'neighbourhood',
  'suburb',
  'quarter',
  'city',
  'town',
  'village',
  'hamlet',
  'municipality',
  'district',
  'county',
  'state',
  'region',
  'country',
  'postcode',
  'continent',
};

/// Whether [place] is a shop/business/point of interest worth prompting a
/// review for.
///
/// Excluded: the device's own position, a dropped pin, a Mapbox geocoding
/// address feature and anything that reads as an address, a road or an
/// administrative area (no category, or one of [_nonPoiCategories]). An
/// OpenStreetMap POI tag is a hard yes, since the place lookup can fill in tags
/// the provider's category did not carry.
bool isReviewablePlace(Place place) {
  final String id = place.id.trim();
  if (id.isEmpty || id == 'current-location' || id.startsWith('picked-')) {
    return false;
  }
  if (id.toLowerCase().startsWith('address.')) {
    // Mapbox Geocoding's `address.<n>` features are street addresses.
    return false;
  }
  // A published OpenStreetMap POI tag settles it, even without a category.
  for (final String key in _poiTagKeys) {
    if (place.osmTags.containsKey(key)) {
      return true;
    }
  }
  final String? category = place.category?.trim().toLowerCase();
  if (category == null || category.isEmpty) {
    return false;
  }
  return !_nonPoiCategories.contains(category);
}

/// OpenStreetMap keys that mark an element as a business/POI (mirrors
/// `OverpassPlaceMapper._categoryKeys`).
const List<String> _poiTagKeys = <String>[
  'shop',
  'amenity',
  'tourism',
  'leisure',
  'craft',
  'office',
  'healthcare',
  'historic',
];
