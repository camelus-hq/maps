/// What kind of thing a [Place] is, as far as the provider could tell.
///
/// The geocoders return a coarse feature class alongside a result
/// (Mapbox Geocoding's `place_type`, Photon's `type`); it is what lets the app
/// treat "Berlin" as an *area* to outline and zoom to, rather than a point to
/// drop a pin on. [poi] is the safe default: an unknown or ordinary result
/// behaves exactly as before.
enum PlaceKind {
  /// A point of interest, a shop, a venue — a point on the map.
  poi,

  /// A house, a building, a street number — a point on the map.
  address,

  /// A street or road, which has a (usually thin) extent to highlight.
  street,

  /// A neighbourhood (Photon `suburb` / Mapbox `neighborhood`).
  neighborhood,

  /// A locality / suburb-level place (Mapbox `locality`).
  locality,

  /// A district (Mapbox `district`).
  district,

  /// A town or city (Mapbox `place`, Photon `city`).
  city,

  /// A state, province or region (Mapbox `region`, Photon `state`).
  region,

  /// A country.
  country;

  /// Whether the place is an **area** whose selection should highlight its
  /// extent and zoom the camera to fit it — instead of dropping a pin at its
  /// centre. Streets count: a street is a thin area.
  bool get isArea => switch (this) {
    poi || address => false,
    street ||
    neighborhood ||
    locality ||
    district ||
    city ||
    region ||
    country => true,
  };
}
