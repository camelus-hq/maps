import '../entities/area_outline.dart';
import '../entities/place.dart';

/// Fetches the drawable outline of an area result (a region, city or street).
///
/// Implemented in `data/` against OpenStreetMap (the Overpass API returns the
/// boundary relation's member geometry) and by an in-memory fake for tests and
/// keyless runs. Backed by a real network call, so callers draw the coarse
/// [Place.bounds] rectangle first and replace it when this resolves.
///
/// Returns `null` when no outline can be produced (not an OSM element, nothing
/// drawn, hostile response) — the caller keeps the coarse rectangle, never
/// crashes.
abstract interface class AreaOutlineSource {
  /// The outline of [place], or `null` when it cannot be fetched.
  ///
  /// Throws an [AppException] when the lookup could not be made (network,
  /// timeout) — the caller falls back to the coarse rectangle.
  Future<AreaOutline?> outlineFor(Place place);
}
