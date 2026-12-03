import '../../core/errors/app_exception.dart';
import '../../core/errors/result.dart';
import '../entities/lat_lon.dart';
import '../entities/lat_lon_bounds.dart';
import '../entities/place.dart';
import '../ports/search_service.dart';

/// Finds points of interest of a canonical [categoryId] near the user.
///
/// The first pass is deliberately local — a one-kilometre radius around the
/// browse centre (the map viewport when there is one, else the user's
/// location). If that yields fewer than [minResults] places the search widens
/// along [radiusLadderMeters], up to [maxRadiusMeters]. The empty state names
/// that ceiling ("no places found within 250 km"), so a genuinely empty area is
/// reported honestly rather than as "nothing nearby".
class BrowseCategory {
  const BrowseCategory(this._searchService);

  final SearchService _searchService;

  /// The first, tight search area: what "nearby" means.
  static const double initialRadiusMeters = 1000;

  /// The furthest the search will widen before giving up. The empty state shows
  /// this limit.
  static const double maxRadiusMeters = 250000;

  /// A browse tries to fill the sheet with at least this many places before it
  /// stops widening the search.
  static const int minResults = 3;

  /// The search radius ladder (metres): the tight first pass, then wider passes
  /// roughly five times the last, up to [maxRadiusMeters]. The loop stops as
  /// soon as a pass returns [minResults] places.
  static const List<double> radiusLadderMeters = <double>[
    initialRadiusMeters,
    5000,
    25000,
    maxRadiusMeters,
  ];

  Future<Result<List<Place>>> call(
    String categoryId, {
    required LatLon proximity,
    LatLonBounds? bounds,
  }) async {
    final String id = categoryId.trim();
    if (id.isEmpty) {
      return const Err(ValidationException('Category is required'));
    }
    // Browse around what the user is looking at (the map viewport) when we have
    // one, else around their location.
    final LatLon center = bounds?.center ?? proximity;
    List<Place> best = const <Place>[];
    try {
      for (final double radius in radiusLadderMeters) {
        final List<Place> places = await _searchService.nearbyCategory(
          id,
          proximity: proximity,
          bounds: LatLonBounds.around(center, radiusMeters: radius),
        );
        if (places.length > best.length) {
          best = places;
        }
        if (best.length >= minResults) {
          break;
        }
      }
      return Ok(best);
    } on AppException catch (error) {
      // A wider pass can fail (a broad query can time out) after a narrower one
      // already found places: keep what we have rather than throwing the
      // results away. Only a total failure with nothing to show is an error.
      return best.isEmpty ? Err(error) : Ok(best);
    } catch (error) {
      return best.isEmpty
          ? Err(UnknownException('Category search failed', cause: error))
          : Ok(best);
    }
  }
}
