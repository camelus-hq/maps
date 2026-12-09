import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/app_settings.dart';

/// The language setting: an explicit choice wins, `system` follows the device,
/// and an unsupported device language falls back to English (the requirement).
void main() {
  group('AppLanguage storage', () {
    test('every value round-trips by name', () {
      for (final AppLanguage language in AppLanguage.values) {
        expect(appLanguageFromStorage(language.name), language);
      }
    });

    test('a renamed or missing value falls back to the system default', () {
      expect(appLanguageFromStorage('klingon'), defaultAppLanguage);
      expect(appLanguageFromStorage(null), defaultAppLanguage);
      expect(defaultAppLanguage, AppLanguage.system);
    });

    test('each language carries its ISO-639-1 code', () {
      expect(AppLanguage.system.code, isNull);
      expect(AppLanguage.english.code, 'en');
      expect(AppLanguage.german.code, 'de');
      expect(AppLanguage.polish.code, 'pl');
    });
  });

  group('resolveAppLanguageCode', () {
    test('an explicit language wins over the device', () {
      expect(resolveAppLanguageCode(AppLanguage.german, <String>['fr']), 'de');
      expect(
        resolveAppLanguageCode(AppLanguage.polish, <String>['en', 'de']),
        'pl',
      );
    });

    test('system follows the first supported device language', () {
      expect(
        resolveAppLanguageCode(AppLanguage.system, <String>['fr', 'de']),
        'de',
      );
      expect(resolveAppLanguageCode(AppLanguage.system, <String>['pl']), 'pl');
    });

    test('system falls back to English when nothing is supported', () {
      expect(
        resolveAppLanguageCode(AppLanguage.system, <String>['fr', 'es']),
        'en',
      );
      expect(
        resolveAppLanguageCode(AppLanguage.system, const <String>[]),
        'en',
      );
    });

    test('device language codes are matched case-insensitively', () {
      expect(resolveAppLanguageCode(AppLanguage.system, <String>['PL']), 'pl');
      expect(resolveAppLanguageCode(AppLanguage.system, <String>['En']), 'en');
    });
  });
}
