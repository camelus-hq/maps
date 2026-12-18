import '../../../core/utils/currency.dart';
import '../../../core/utils/opening_hours.dart';
import '../../../core/utils/osm_payments.dart';
import '../../../domain/entities/cycling_options.dart';
import '../../../domain/entities/place_category.dart';
import '../../../domain/entities/price_range.dart';
import '../../../domain/entities/transit.dart';
import '../../../domain/entities/walking_options.dart';
import '../../../l10n/l10n.dart';

// Localized labels for domain enums/catalogs whose `.label` is a plain English
// string. The domain keeps its English `label` (it is the canonical, wire- and
// matching-safe value); the UI shows these instead. An id/enum we have no
// translation for falls back to the English label, so this can never blank a
// chip.

/// The localized label for a browse [category].
String placeCategoryLabel(AppLocalizations l10n, PlaceCategory category) =>
    switch (category.id) {
      'bar' => l10n.catBar,
      'biergarten' => l10n.catBiergarten,
      'cafe' => l10n.catCafe,
      'fast_food' => l10n.catFastFood,
      'food_court' => l10n.catFoodCourt,
      'ice_cream' => l10n.catIceCream,
      'pub' => l10n.catPub,
      'restaurant' => l10n.catRestaurant,
      'bicycle_parking' => l10n.catBicycleParking,
      'bicycle_repair_station' => l10n.catBicycleRepairStation,
      'bicycle_rental' => l10n.catBicycleRental,
      'bicycle_wash' => l10n.catBicycleWash,
      'boat_rental' => l10n.catBoatRental,
      'boat_sharing' => l10n.catBoatSharing,
      'boat_storage' => l10n.catBoatStorage,
      'bus_station' => l10n.catBusStation,
      'car_rental' => l10n.catCarRental,
      'car_sharing' => l10n.catCarSharing,
      'car_wash' => l10n.catCarWash,
      'charging_station' => l10n.catChargingStation,
      'compressed_air' => l10n.catCompressedAir,
      'driver_training' => l10n.catDriverTraining,
      'ferry_terminal' => l10n.catFerryTerminal,
      'fuel' => l10n.catFuel,
      'grit_bin' => l10n.catGritBin,
      'motorcycle_parking' => l10n.catMotorcycleParking,
      'parking' => l10n.catParking,
      'parking_entrance' => l10n.catParkingEntrance,
      'parking_space' => l10n.catParkingSpace,
      'taxi' => l10n.catTaxi,
      'vehicle_inspection' => l10n.catVehicleInspection,
      'weighbridge' => l10n.catWeighbridge,
      'bbq' => l10n.catBbq,
      'bench' => l10n.catBench,
      'check_in' => l10n.catCheckIn,
      'dog_toilet' => l10n.catDogToilet,
      'dressing_room' => l10n.catDressingRoom,
      'drinking_water' => l10n.catDrinkingWater,
      'give_box' => l10n.catGiveBox,
      'lounge' => l10n.catLounge,
      'mailroom' => l10n.catMailroom,
      'parcel_locker' => l10n.catParcelLocker,
      'shelter' => l10n.catShelter,
      'shower' => l10n.catShower,
      'telephone' => l10n.catTelephone,
      'toilets' => l10n.catToilets,
      'water_point' => l10n.catWaterPoint,
      'watering_place' => l10n.catWateringPlace,
      'grocery' => l10n.catGrocery,
      'park' => l10n.catPark,
      'hotel' => l10n.catHotel,
      'college' => l10n.catCollege,
      'dancing_school' => l10n.catDancingSchool,
      'driving_school' => l10n.catDrivingSchool,
      'first_aid_school' => l10n.catFirstAidSchool,
      'kindergarten' => l10n.catKindergarten,
      'language_school' => l10n.catLanguageSchool,
      'library' => l10n.catLibrary,
      'music_school' => l10n.catMusicSchool,
      'research_institute' => l10n.catResearchInstitute,
      'school' => l10n.catSchool,
      'surf_school' => l10n.catSurfSchool,
      'toy_library' => l10n.catToyLibrary,
      'traffic_park' => l10n.catTrafficPark,
      'training' => l10n.catTraining,
      'university' => l10n.catUniversity,
      'clinic' => l10n.catClinic,
      'dentist' => l10n.catDentist,
      'doctors' => l10n.catDoctors,
      'hospital' => l10n.catHospital,
      'nursing_home' => l10n.catNursingHome,
      'pharmacy' => l10n.catPharmacy,
      'social_facility' => l10n.catSocialFacility,
      'veterinary' => l10n.catVeterinary,
      'atm' => l10n.catAtm,
      'bank' => l10n.catBank,
      'bureau_de_change' => l10n.catBureauDeChange,
      'money_transfer' => l10n.catMoneyTransfer,
      'payment_centre' => l10n.catPaymentCentre,
      'payment_terminal' => l10n.catPaymentTerminal,
      'arts_centre' => l10n.catArtsCentre,
      'casino' => l10n.catCasino,
      'cinema' => l10n.catCinema,
      'community_centre' => l10n.catCommunityCentre,
      'conference_centre' => l10n.catConferenceCentre,
      'events_venue' => l10n.catEventsVenue,
      'exhibition_centre' => l10n.catExhibitionCentre,
      'fountain' => l10n.catFountain,
      'gambling' => l10n.catGambling,
      'music_venue' => l10n.catMusicVenue,
      'nightclub' => l10n.catNightclub,
      'planetarium' => l10n.catPlanetarium,
      'public_bookcase' => l10n.catPublicBookcase,
      'social_centre' => l10n.catSocialCentre,
      'stage' => l10n.catStage,
      'studio' => l10n.catStudio,
      'theatre' => l10n.catTheatre,
      'courthouse' => l10n.catCourthouse,
      'fire_station' => l10n.catFireStation,
      'police' => l10n.catPolice,
      'post_box' => l10n.catPostBox,
      'post_depot' => l10n.catPostDepot,
      'post_office' => l10n.catPostOffice,
      'prison' => l10n.catPrison,
      'ranger_station' => l10n.catRangerStation,
      'townhall' => l10n.catTownhall,
      'recycling' => l10n.catRecycling,
      'sanitary_dump_station' => l10n.catSanitaryDumpStation,
      'waste_basket' => l10n.catWasteBasket,
      'waste_disposal' => l10n.catWasteDisposal,
      'waste_transfer_station' => l10n.catWasteTransferStation,
      'animal_boarding' => l10n.catAnimalBoarding,
      'animal_shelter' => l10n.catAnimalShelter,
      'animal_training' => l10n.catAnimalTraining,
      'baking_oven' => l10n.catBakingOven,
      'clock' => l10n.catClock,
      'crematorium' => l10n.catCrematorium,
      'dive_centre' => l10n.catDiveCentre,
      'funeral_hall' => l10n.catFuneralHall,
      'grave_yard' => l10n.catGraveYard,
      'hunting_stand' => l10n.catHuntingStand,
      'hydrant' => l10n.catHydrant,
      'internet_cafe' => l10n.catInternetCafe,
      'kitchen' => l10n.catKitchen,
      'kneipp_water_cure' => l10n.catKneippWaterCure,
      'lounger' => l10n.catLounger,
      'marketplace' => l10n.catMarketplace,
      'monastery' => l10n.catMonastery,
      'mortuary' => l10n.catMortuary,
      'photo_booth' => l10n.catPhotoBooth,
      'place_of_worship' => l10n.catPlaceOfWorship,
      'public_bath' => l10n.catPublicBath,
      'vending_machine' => l10n.catVendingMachine,
      _ => category.label,
    };

/// Like [placeCategoryForSearch], but also matches the *localized* display name
/// of each category. A query that names a category in the interface language —
/// German "Tankstellen", Polish "Parki" — resolves to the same category chip as
/// its English name, so the suggestion at the top of the results works in the
/// target language too. English ids/labels/synonyms still match first.
///
/// The comparison folds diacritics, so a query typed without them still finds
/// the label: German "Briefkasten" matches the "Briefkästen" chip.
PlaceCategory? placeCategoryForSearchLocalized(
  AppLocalizations l10n,
  String? query,
) {
  final PlaceCategory? direct = placeCategoryForSearch(query);
  if (direct != null) {
    return direct;
  }
  if (query == null) {
    return null;
  }
  final String value = _foldForMatch(query.trim());
  if (value.isEmpty) {
    return null;
  }
  for (final PlaceCategory category in placeCategories) {
    if (_foldForMatch(placeCategoryLabel(l10n, category)) == value) {
      return category;
    }
  }
  return null;
}

/// Diacritics folded to their ASCII base so a query typed without them still
/// matches the localized label ("Briefkasten" → "Briefkästen").
const Map<String, String> _diacriticFold = <String, String>{
  'ä': 'a',
  'ö': 'o',
  'ü': 'u',
  'ß': 'ss',
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ç': 'c',
  'ñ': 'n',
  'ą': 'a',
  'ć': 'c',
  'ę': 'e',
  'ł': 'l',
  'ń': 'n',
  'ś': 's',
  'ź': 'z',
  'ż': 'z',
};

/// Lower-cases [value] and strips the [_diacriticFold] characters, for a lenient
/// whole-label match.
String _foldForMatch(String value) {
  final StringBuffer out = StringBuffer();
  for (final int rune in value.toLowerCase().runes) {
    final String ch = String.fromCharCode(rune);
    out.write(_diacriticFold[ch] ?? ch);
  }
  return out.toString();
}

/// The localized heading for a picker [group].
String categoryGroupLabel(AppLocalizations l10n, String group) =>
    switch (group) {
      'Sustenance' => l10n.catGroupSustenance,
      'Transportation' => l10n.catGroupTransportation,
      'Facilities' => l10n.catGroupFacilities,
      'Shops & leisure' => l10n.catGroupShopsLeisure,
      'Education' => l10n.catGroupEducation,
      'Healthcare' => l10n.catGroupHealthcare,
      'Financial' => l10n.catGroupFinancial,
      'Entertainment & culture' => l10n.catGroupEntertainmentCulture,
      'Public service' => l10n.catGroupPublicService,
      'Waste management' => l10n.catGroupWasteManagement,
      'Other amenities' => l10n.catGroupOtherAmenities,
      _ => group,
    };

/// The localized label for a public-transport [mode].
String transitModeLabel(AppLocalizations l10n, TransitMode mode) =>
    switch (mode) {
      TransitMode.walk => l10n.modeWalk,
      TransitMode.bike => l10n.transitModeBike,
      TransitMode.car => l10n.transitModeCar,
      TransitMode.bus || TransitMode.regionalBus => l10n.transitModeBus,
      TransitMode.coach => l10n.transitModeCoach,
      TransitMode.trolleybus => l10n.transitModeTrolleybus,
      TransitMode.tram => l10n.transitModeTram,
      TransitMode.subway || TransitMode.metro => l10n.transitModeSubway,
      TransitMode.rail => l10n.transitModeTrain,
      TransitMode.regionalRail => l10n.transitModeRegionalTrain,
      TransitMode.highSpeedRail => l10n.transitModeHighSpeedTrain,
      TransitMode.longDistanceRail => l10n.transitModeLongDistanceTrain,
      TransitMode.nightRail => l10n.transitModeNightTrain,
      TransitMode.suburbanRail => l10n.transitModeSuburbanTrain,
      TransitMode.ferry => l10n.transitModeFerry,
      TransitMode.cableCar => l10n.transitModeCableCar,
      TransitMode.aerialLift => l10n.transitModeAerialLift,
      TransitMode.funicular => l10n.transitModeFunicular,
      TransitMode.monorail => l10n.transitModeMonorail,
      TransitMode.other => l10n.modeTransit,
    };

/// The localized label for a "Prefer" group.
String transitModeGroupLabel(AppLocalizations l10n, TransitModeGroup group) =>
    switch (group) {
      TransitModeGroup.bus => l10n.transitModeBus,
      TransitModeGroup.tram => l10n.transitModeTram,
      TransitModeGroup.subway => l10n.transitModeSubway,
      TransitModeGroup.train => l10n.transitModeTrain,
      TransitModeGroup.ferry => l10n.transitModeFerry,
    };

/// The localized label for a pedestrian type.
String pedestrianTypeLabel(AppLocalizations l10n, PedestrianType type) =>
    switch (type) {
      PedestrianType.foot => l10n.pedestrianFoot,
      PedestrianType.wheelchair => l10n.pedestrianWheelchair,
      PedestrianType.blind => l10n.pedestrianBlind,
    };

/// The localized label for a bicycle type.
String bicycleTypeLabel(AppLocalizations l10n, BicycleType type) =>
    switch (type) {
      BicycleType.road => l10n.bicycleRoad,
      BicycleType.hybrid => l10n.bicycleHybrid,
      BicycleType.cross => l10n.bicycleCross,
      BicycleType.mountain => l10n.bicycleMountain,
    };

/// The localized short weekday name for an [OpeningDay].
String openingDayNameLabel(AppLocalizations l10n, OpeningDay day) =>
    switch (day.weekday) {
      1 => l10n.weekdayMon,
      2 => l10n.weekdayTue,
      3 => l10n.weekdayWed,
      4 => l10n.weekdayThu,
      5 => l10n.weekdayFri,
      6 => l10n.weekdaySat,
      7 => l10n.weekdaySun,
      _ => day.dayName,
    };

/// The localized hours label for an [OpeningDay]: `09:00-18:00`, or the
/// localized `Closed` / `24 hours`.
String openingDayHoursLabel(AppLocalizations l10n, OpeningDay day) {
  if (day.isClosed) {
    return l10n.hoursClosed;
  }
  if (day.isAllDay) {
    return l10n.hours24;
  }
  return day.hoursLabel;
}

/// The localized name of a payment method. Brand names (Visa, PayPal, …)
/// keep the catalog's own spelling; only the generic methods are translated.
String paymentMethodLabel(AppLocalizations l10n, OsmPaymentMethod method) =>
    switch (method.suffix) {
      'cash' => l10n.paymentCash,
      'coins' => l10n.paymentCoins,
      'notes' => l10n.paymentBanknotes,
      'cheque' => l10n.paymentCheque,
      'cards' => l10n.paymentCards,
      'debit_cards' => l10n.paymentDebitCards,
      'credit_cards' => l10n.paymentCreditCards,
      'contactless' => l10n.paymentContactless,
      'qr_code' => l10n.paymentQrCode,
      'membership_card' => l10n.paymentMembershipCard,
      'electronic_purses' => l10n.paymentElectronicPurse,
      'stored_value_card' => l10n.paymentStoredValueCard,
      'fuel_cards' => l10n.paymentFuelCards,
      _ => method.label,
    };

/// The understandable per-person price band, with the `Free of charge`
/// case localized (the paid bands are a currency symbol + amounts).
String priceRangeValueLabel(
  AppLocalizations l10n,
  PriceRange range,
  CurrencyInfo currency,
) => range.isFree ? l10n.freeOfCharge : range.valueLabel(currency);

/// The short price band (`Free` or `€€`).
String priceRangeShortLabel(
  AppLocalizations l10n,
  PriceRange range,
  String currencySymbol,
) => range.isFree ? l10n.free : range.shortLabel(currencySymbol);
