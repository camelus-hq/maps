import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/utils/currency.dart';
import 'package:openmaps/core/utils/opening_hours.dart';
import 'package:openmaps/core/utils/osm_payments.dart';
import 'package:openmaps/domain/entities/cycling_options.dart';
import 'package:openmaps/domain/entities/place_category.dart';
import 'package:openmaps/domain/entities/price_range.dart';
import 'package:openmaps/domain/entities/transit.dart';
import 'package:openmaps/domain/entities/walking_options.dart';
import 'package:openmaps/features/common/entity_labels.dart';
import 'package:openmaps/l10n/l10n.dart';

/// The presentation-layer labels for domain enums/catalogs: every category has a
/// translation, the fallback is the English label, and the other enums follow
/// the app language.
void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations de = lookupAppLocalizations(const Locale('de'));
  final AppLocalizations pl = lookupAppLocalizations(const Locale('pl'));

  test('every browse category has a localized label', () {
    for (final PlaceCategory category in placeCategories) {
      expect(
        placeCategoryLabel(en, category),
        category.label,
        reason: 'English must match the domain label for ${category.id}',
      );
      expect(placeCategoryLabel(de, category), isNotEmpty, reason: category.id);
      expect(placeCategoryLabel(pl, category), isNotEmpty, reason: category.id);
    }
    expect(placeCategoryLabel(de, placeCategoryById('cafe')!), 'Cafés');
    expect(placeCategoryLabel(pl, placeCategoryById('park')!), 'Parki');
    expect(
      placeCategoryLabel(de, placeCategoryById('drinking_water')!),
      'Trinkwasserstellen',
    );
  });

  test('an unmapped category id falls back to the English label', () {
    const PlaceCategory unknown = PlaceCategory('x_custom', 'Custom', 'Other');
    expect(placeCategoryLabel(de, unknown), 'Custom');
  });

  test('placeCategoryForSearchLocalized matches the target-language name', () {
    // English still resolves first, unchanged.
    expect(placeCategoryForSearchLocalized(de, 'coffee')?.id, 'cafe');
    expect(placeCategoryForSearchLocalized(de, 'cafe')?.id, 'cafe');
    // The localized label resolves too, and case-insensitively.
    expect(placeCategoryForSearchLocalized(de, 'Cafés')?.id, 'cafe');
    expect(placeCategoryForSearchLocalized(de, 'tankstellen')?.id, 'fuel');
    expect(placeCategoryForSearchLocalized(de, 'Toiletten')?.id, 'toilets');
    expect(placeCategoryForSearchLocalized(pl, 'Parki')?.id, 'park');
    expect(
      placeCategoryForSearchLocalized(de, 'Trinkwasserstellen')?.id,
      'drinking_water',
    );
    // Diacritics are folded, so the singular/unaccented form matches too.
    expect(placeCategoryForSearchLocalized(de, 'briefkästen')?.id, 'post_box');
    expect(placeCategoryForSearchLocalized(de, 'Briefkasten')?.id, 'post_box');
    expect(placeCategoryForSearchLocalized(de, 'BRIEFKASTEN')?.id, 'post_box');
    // A place name (or an unknown category) is never swallowed.
    expect(placeCategoryForSearchLocalized(de, 'Harbour Coffee'), isNull);
    expect(placeCategoryForSearchLocalized(de, ''), isNull);
    expect(placeCategoryForSearchLocalized(de, null), isNull);
  });

  test('group headings localize', () {
    expect(categoryGroupLabel(en, 'Facilities'), 'Facilities');
    expect(categoryGroupLabel(de, 'Facilities'), 'Einrichtungen');
    expect(categoryGroupLabel(pl, 'Facilities'), 'Udogodnienia');
    expect(
      categoryGroupLabel(de, 'Entertainment & culture'),
      'Unterhaltung & Kultur',
    );
  });

  test('transit mode labels localize', () {
    expect(transitModeLabel(en, TransitMode.rail), 'Train');
    expect(transitModeLabel(de, TransitMode.rail), 'Zug');
    expect(transitModeLabel(pl, TransitMode.tram), 'Tramwaj');
    expect(transitModeLabel(de, TransitMode.other), 'ÖPNV');
    expect(transitModeGroupLabel(de, TransitModeGroup.subway), 'U-Bahn');
    expect(transitModeGroupLabel(en, TransitModeGroup.train), 'Train');
  });

  test('pedestrian and bicycle labels localize', () {
    expect(pedestrianTypeLabel(en, PedestrianType.wheelchair), 'Wheelchair');
    expect(
      pedestrianTypeLabel(pl, PedestrianType.wheelchair),
      'Wózek inwalidzki',
    );
    expect(bicycleTypeLabel(de, BicycleType.mountain), 'Mountainbike');
  });

  test('weekday short names and hours labels localize', () {
    const OpeningDay monday = OpeningDay(weekday: 1, ranges: <OpeningRange>[]);
    expect(openingDayNameLabel(en, monday), 'Mon');
    expect(openingDayNameLabel(de, monday), 'Mo');
    expect(openingDayNameLabel(pl, monday), 'Pon');
    expect(openingDayHoursLabel(en, monday), 'Closed');
    expect(openingDayHoursLabel(de, monday), 'Geschlossen');
  });

  test('payment method labels localize generic methods, keep brands', () {
    const OsmPaymentMethod cash = OsmPaymentMethod(
      key: 'payment:cash',
      suffix: 'cash',
      label: 'Cash',
      value: 'yes',
    );
    const OsmPaymentMethod visa = OsmPaymentMethod(
      key: 'payment:visa',
      suffix: 'visa',
      label: 'Visa',
      value: 'yes',
    );
    expect(paymentMethodLabel(de, cash), 'Bargeld');
    expect(paymentMethodLabel(pl, cash), 'Gotówka');
    // A brand name is unchanged.
    expect(paymentMethodLabel(de, visa), 'Visa');
  });

  test('price labels localize the free case', () {
    final CurrencyInfo euro = currencyForRegion('DE');
    expect(priceRangeShortLabel(de, PriceRange.free, euro.symbol), 'Kostenlos');
    expect(priceRangeValueLabel(pl, PriceRange.free, euro), 'Bezpłatnie');
    // A paid band is a currency symbol + amounts, identical to the domain form.
    expect(
      priceRangeValueLabel(en, PriceRange.inexpensive, euro),
      PriceRange.inexpensive.valueLabel(euro),
    );
  });
}
