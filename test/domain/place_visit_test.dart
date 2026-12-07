import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/place_visit.dart';
import 'package:openmaps/domain/entities/review_place.dart';

void main() {
  const LatLon here = LatLon(52.52, 13.405);

  group('isReviewablePlace', () {
    test('a business/POI with a category is reviewable', () {
      expect(
        isReviewablePlace(
          const Place(
            id: 'node/1',
            name: 'Café',
            position: here,
            category: 'cafe',
          ),
        ),
        isTrue,
      );
    });

    test(
      'an ordinary result with no category is not (address/street/town)',
      () {
        expect(
          isReviewablePlace(
            const Place(id: 'node/2', name: '12 Main St', position: here),
          ),
          isFalse,
        );
      },
    );

    test('address-like categories are not reviewable', () {
      for (final String category in <String>[
        'house',
        'building',
        'residential',
        'city',
        'postcode',
      ]) {
        expect(
          isReviewablePlace(
            Place(
              id: 'way/3',
              name: 'Home',
              position: here,
              category: category,
            ),
          ),
          isFalse,
          reason: category,
        );
      }
    });

    test('the current location and dropped pins are not reviewable', () {
      expect(
        isReviewablePlace(
          const Place(
            id: 'current-location',
            name: 'Your location',
            position: here,
            category: 'cafe',
          ),
        ),
        isFalse,
      );
      expect(
        isReviewablePlace(
          const Place(
            id: 'picked-52.52-13.405',
            name: 'Dropped pin',
            position: here,
            category: 'cafe',
          ),
        ),
        isFalse,
      );
    });

    test('a Mapbox geocoding address feature is not reviewable', () {
      expect(
        isReviewablePlace(
          const Place(
            id: 'address.12345',
            name: '12 Main St',
            position: here,
            category: 'cafe',
          ),
        ),
        isFalse,
      );
    });

    test('an OpenStreetMap POI tag is reviewable even without a category', () {
      expect(
        isReviewablePlace(
          const Place(
            id: 'way/42',
            name: 'Kiosk',
            position: here,
            osmTags: <String, String>{'shop': 'kiosk'},
          ),
        ),
        isTrue,
      );
    });

    test('an empty id is never reviewable', () {
      expect(
        isReviewablePlace(
          const Place(id: '', name: 'x', position: here, category: 'cafe'),
        ),
        isFalse,
      );
    });
  });

  group('PlaceVisit', () {
    test('derives the review place key and rebuilds the place', () {
      final PlaceVisit visit = PlaceVisit(
        placeId: 'node/7',
        name: 'Café',
        position: here,
        category: 'cafe',
        address: '1 Street',
        countryCode: 'DE',
        visitedAt: _fixed,
      );
      expect(visit.placeKey, ReviewPlace.keyFor('node/7'));
      final Place place = visit.toPlace();
      expect(place.id, 'node/7');
      expect(place.name, 'Café');
      expect(place.category, 'cafe');
      expect(place.address, '1 Street');
      expect(place.countryCode, 'DE');
      expect(place.position, here);
    });
  });
}

final DateTime _fixed = DateTime.utc(2026, 1, 2, 3, 4, 5);
