import '../../domain/entities/friend.dart';
import '../../domain/ports/social_service.dart';
import 'push_notification_content.dart';

/// Resolves a Nostr sender's display name for a notification.
///
/// A live-share payload deliberately carries no name (see `LiveLocationPayload`),
/// so the receiver looks it up from the sender's published kind-0 profile.
/// Bounded and best-effort: a slow, missing or unreachable profile returns
/// `null`, and the content class falls back to the shortened key.
class SenderNameResolver {
  const SenderNameResolver({
    required this.social,
    this.timeout = const Duration(seconds: 4),
  });

  final SocialService social;

  /// The longest we wait for a profile before raising the notification anyway.
  final Duration timeout;

  /// The sender's display name, or `null` when it cannot be resolved in time.
  Future<String?> resolve(String pubkey) async {
    try {
      final Friend friend = await social
          .resolveProfile(pubkey)
          .timeout(timeout);
      final String? name = friend.displayName?.trim();
      return (name == null || name.isEmpty) ? null : name;
    } catch (_) {
      // A profile is a nicety; the notification still shows with the raw key.
      return null;
    }
  }
}

/// Builds the notification for a decrypted rumor, resolving the sender's
/// profile name on a best-effort basis.
///
/// Shared by the foreground bridge and the background isolate so both label a
/// sender the same way. The content is first built **without** a name: a kind we
/// do not surface — including a live-share update or stop — returns `null`
/// there, so it never spends a profile lookup. Only a kind we actually surface
/// pays for one, and a failed lookup still leaves the localised body and the
/// key-derived title intact.
Future<PushNotificationContent?> buildPushNotification({
  required SocialService social,
  required int kind,
  required String content,
  required String senderPubkey,
  required PushNotificationStrings strings,
}) async {
  final PushNotificationContent? unnamed =
      PushNotificationContent.fromDecryptedEvent(
        kind: kind,
        content: content,
        senderPubkey: senderPubkey,
        strings: strings,
      );
  if (unnamed == null) {
    return null;
  }
  final String? senderName = await SenderNameResolver(social: social)
      .resolve(senderPubkey);
  if (senderName == null) {
    return unnamed;
  }
  return PushNotificationContent.fromDecryptedEvent(
    kind: kind,
    content: content,
    senderPubkey: senderPubkey,
    senderName: senderName,
    strings: strings,
  );
}
