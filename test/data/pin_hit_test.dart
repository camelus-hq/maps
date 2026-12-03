import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/mapbox/pin_hit_test.dart';

/// The map draws its own pins and matches taps against them in map pixels,
/// because the annotation plugin's click events do not fire for our managers on
/// Android. These pin the tappable region so a tap on the body selects the pin
/// while a tap well away from it falls through to the map POI.
void main() {
  group('tipPinContains (result/review pins hang above the anchor)', () {
    test('accepts a tap on the pin body above the tip', () {
      // Anchor at (100, 200); the body extends up and a little either side.
      expect(tipPinContains(100, 150, 100, 200), isTrue);
      expect(tipPinContains(88, 180, 100, 200), isTrue);
      expect(tipPinContains(112, 180, 100, 200), isTrue);
    });

    test('accepts a tap just below the tip but not far below', () {
      expect(tipPinContains(100, 205, 100, 200), isTrue);
      expect(tipPinContains(100, 215, 100, 200), isFalse);
    });

    test('rejects a tap beside or above the drawn body', () {
      expect(tipPinContains(140, 150, 100, 200), isFalse);
      expect(tipPinContains(100, 100, 100, 200), isFalse);
      // A POI label well above the pin is not the pin.
      expect(tipPinContains(100, 40, 100, 200), isFalse);
    });

    test('honours custom box dimensions', () {
      expect(
        tipPinContains(100, 100, 100, 200, halfWidth: 60, height: 120),
        isTrue,
      );
      expect(
        tipPinContains(100, 100, 100, 200, halfWidth: 5, height: 20),
        isFalse,
      );
    });
  });

  group('centredPinContains (friend badge)', () {
    test('accepts a tap within the avatar and name pill', () {
      expect(centredPinContains(100, 200, 100, 200), isTrue);
      expect(centredPinContains(128, 230, 100, 200), isTrue);
    });

    test('rejects a tap outside the badge', () {
      expect(centredPinContains(200, 200, 100, 200), isFalse);
      expect(centredPinContains(100, 300, 100, 200), isFalse);
    });
  });
}
