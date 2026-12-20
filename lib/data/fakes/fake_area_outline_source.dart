import '../../domain/entities/area_outline.dart';
import '../../domain/entities/lat_lon_bounds.dart';
import '../../domain/entities/place.dart';
import '../../domain/ports/area_outline_source.dart';

/// In-memory [AreaOutlineSource]; the real Overpass adapter lives in `data/osm/`.
///
/// The keyless default, and the fallback for the Mapbox search backend whose
/// result ids are not OSM elements: it draws the coarse rectangle the geocoder
/// reported, which is all the app needs for the zoom and a usable highlight.
class FakeAreaOutlineSource implements AreaOutlineSource {
  const FakeAreaOutlineSource();

  @override
  Future<AreaOutline?> outlineFor(Place place) async {
    final LatLonBounds? bounds = place.bounds;
    if (bounds == null) {
      return null;
    }
    return AreaOutline.rectangle(bounds);
  }
}
