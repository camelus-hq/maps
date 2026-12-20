import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/dto/mapbox_geocoding_mapper.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/domain/entities/place_kind.dart';

void main() {
  group('MapboxGeocodingMapper.fromFeature', () {
    test('maps a well-formed feature', () {
      final Place? place = MapboxGeocodingMapper.fromFeature(<String, Object?>{
        'id': 'poi.123',
        'text': 'Harbour Coffee',
        'place_name': 'Harbour Coffee, 1 Lantern Way, Berlin',
        'center': <Object?>[13.4075, 52.5210],
        'properties': <String, Object?>{'category': 'cafe'},
      });
      expect(place?.name, 'Harbour Coffee');
      expect(place?.position, const LatLon(52.5210, 13.4075));
      expect(place?.category, 'cafe');
      expect(place?.address, 'Harbour Coffee, 1 Lantern Way, Berlin');
    });

    test('reads the country from the context list or its own short_code', () {
      final Place? fromContext = MapboxGeocodingMapper.fromFeature(
        <String, Object?>{
          'id': 'poi.1',
          'text': 'X',
          'center': <Object?>[13.4, 52.5],
          'properties': <String, Object?>{
            'context': <Object?>[
              <String, Object?>{
                'id': 'country.de',
                'text': 'Germany',
                'short_code': 'de',
              },
            ],
          },
        },
      );
      expect(fromContext?.regionCode, 'DE');

      final Place? country = MapboxGeocodingMapper.fromFeature(
        <String, Object?>{
          'id': 'country.us',
          'text': 'United States',
          'center': <Object?>[-98, 39],
          'properties': <String, Object?>{'short_code': 'us'},
        },
      );
      expect(country?.regionCode, 'US');
    });

    test('falls back to place_name and the categories list', () {
      final Place? place = MapboxGeocodingMapper.fromFeature(<String, Object?>{
        'id': 'b',
        'place_name': 'Somewhere',
        'center': <Object?>[13.4, 52.5],
        'properties': <String, Object?>{
          'categories': <Object?>['restaurant', 'food'],
        },
      });
      expect(place?.name, 'Somewhere');
      expect(place?.category, 'restaurant');
    });

    test('reads an area result\'s kind and bbox', () {
      final Place? place = MapboxGeocodingMapper.fromFeature(<String, Object?>{
        'id': 'place.123',
        'text': 'Berlin',
        'place_name': 'Berlin, Germany',
        'center': <Object?>[13.405, 52.52],
        'place_type': <Object?>['place'],
        'bbox': <Object?>[13.088345, 52.3382448, 13.7611609, 52.6755087],
        'properties': <String, Object?>{
          'context': <Object?>[
            <String, Object?>{'id': 'country.de', 'short_code': 'de'},
          ],
        },
      });
      expect(place?.kind, PlaceKind.city);
      expect(place?.bounds?.west, 13.088345);
      expect(place?.bounds?.south, 52.3382448);
      expect(place?.bounds?.east, 13.7611609);
      expect(place?.bounds?.north, 52.6755087);
    });

    test('defaults to a point with no bounds for a POI or bad bbox', () {
      final Place? poi = MapboxGeocodingMapper.fromFeature(<String, Object?>{
        'id': 'poi.1',
        'text': 'Cafe',
        'center': <Object?>[13.4, 52.5],
        'place_type': <Object?>['poi'],
      });
      expect(poi?.kind, PlaceKind.poi);
      expect(poi?.bounds, isNull);
      expect(poi?.isArea, isFalse);

      final Place? badBox = MapboxGeocodingMapper.fromFeature(<String, Object?>{
        'id': 'place.2',
        'text': 'Nowhere',
        'center': <Object?>[13.4, 52.5],
        'place_type': <Object?>['region'],
        'bbox': <Object?>[1, 2, 'x'],
      });
      expect(badBox?.kind, PlaceKind.region);
      expect(badBox?.bounds, isNull);
    });
  });
}
