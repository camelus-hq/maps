import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_social_service.dart';
import 'package:openmaps/data/nostr/live_location_payload.dart';
import 'package:openmaps/data/notifications/push_notification_builder.dart';
import 'package:openmaps/data/notifications/push_notification_content.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/live_share.dart';

/// One of the fake's demo friends, "Mira".
const String _sender =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

LiveShareBroadcast _broadcast(LiveShareBroadcastKind kind) {
  final DateTime now = DateTime.now();
  return LiveShareBroadcast(
    sessionId: 'session-1',
    kind: kind,
    position: const LatLon(52.52, 13.405),
    sampledAt: now,
    expiresAt: now.add(const Duration(minutes: 30)),
  );
}

void main() {
  group('buildPushNotification', () {
    test('labels a live-share start with the resolved profile name', () async {
      final FakeSocialService social = FakeSocialService();

      final PushNotificationContent? content = await buildPushNotification(
        social: social,
        kind: LiveLocationPayload.rumorKind,
        content: LiveLocationPayload.encode(
          _broadcast(LiveShareBroadcastKind.start),
        ),
        senderPubkey: _sender,
        strings: PushNotificationStrings.english,
      );

      expect(content, isNotNull);
      expect(content!.title, 'Mira');
      expect(content.body, 'is sharing their location with you');
      expect(social.resolveProfileCalls, 1);
    });

    test('does not look up a name for a live-share update', () async {
      final FakeSocialService social = FakeSocialService();

      final PushNotificationContent? content = await buildPushNotification(
        social: social,
        kind: LiveLocationPayload.rumorKind,
        content: LiveLocationPayload.encode(
          _broadcast(LiveShareBroadcastKind.update),
        ),
        senderPubkey: _sender,
        strings: PushNotificationStrings.english,
      );

      expect(content, isNull);
      expect(social.resolveProfileCalls, 0);
    });

    test('does not look up a name for a kind the app ignores', () async {
      final FakeSocialService social = FakeSocialService();

      final PushNotificationContent? content = await buildPushNotification(
        social: social,
        kind: 1,
        content: 'a public note',
        senderPubkey: _sender,
        strings: PushNotificationStrings.english,
      );

      expect(content, isNull);
      expect(social.resolveProfileCalls, 0);
    });

    test('falls back to the short key when no profile resolves', () async {
      final FakeSocialService social = FakeSocialService()
        ..resolveProfileEmptyFirst = 1;

      final PushNotificationContent? content = await buildPushNotification(
        social: social,
        kind: LiveLocationPayload.rumorKind,
        content: LiveLocationPayload.encode(
          _broadcast(LiveShareBroadcastKind.start),
        ),
        senderPubkey: _sender,
        strings: const PushNotificationStrings(
          liveShareSharing: 'teilt ihren Standort mit dir',
        ),
      );

      expect(content, isNotNull);
      expect(content!.title, contains('…'));
      expect(content.body, 'teilt ihren Standort mit dir');
    });

    test('names the sender of a direct message', () async {
      final FakeSocialService social = FakeSocialService();

      final PushNotificationContent? content = await buildPushNotification(
        social: social,
        kind: PushNotificationContent.directMessageKind,
        content: '  see you at the cafe  ',
        senderPubkey: _sender,
        strings: PushNotificationStrings.english,
      );

      expect(content, isNotNull);
      expect(content!.title, 'Mira');
      expect(content.body, 'see you at the cafe');
    });
  });
}
