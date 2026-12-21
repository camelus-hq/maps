import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/notifications/push_notification_content.dart';
import 'package:openmaps/l10n/localizations_lookup.dart';

void main() {
  group('localizationsForLanguageCode', () {
    test('returns the catalog for a shipped language', () {
      expect(
        localizationsForLanguageCode('de').pushLiveShareSharing,
        'teilt ihren Standort mit dir',
      );
      expect(
        localizationsForLanguageCode('pl').pushLiveShareSharing,
        'udostępnia Ci swoją lokalizację',
      );
    });

    test('is case-insensitive and trims', () {
      expect(
        localizationsForLanguageCode(' EN ').pushLiveShareSharing,
        'is sharing their location with you',
      );
    });

    test('falls back to English for a language we do not ship', () {
      expect(
        localizationsForLanguageCode('fr').pushLiveShareSharing,
        'is sharing their location with you',
      );
    });

    test('the English default matches the shipped catalog', () {
      // Two English sources exist (the profile-free constant and the ARB); keep
      // them from drifting.
      expect(
        PushNotificationStrings.english.liveShareSharing,
        localizationsForLanguageCode('en').pushLiveShareSharing,
      );
    });
  });
}
