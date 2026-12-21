import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../data/notifications/push_notification_builder.dart';
import '../data/notifications/push_notification_content.dart';
import '../data/notifications/push_registrar.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/push.dart';
import '../domain/ports/push_messaging.dart';
import '../domain/ports/push_notifications.dart';
import '../domain/ports/social_service.dart';
import '../l10n/l10n.dart';
import 'config.dart';
import 'ports.dart';
import 'settings.dart';

/// Keeps the user's push registration in sync with their identity and token,
/// and turns **foreground** pushes into notifications.
///
/// Owned by [PushNotificationsController]: on start it initializes the transport
/// and registers, then re-registers whenever the identity changes (sign in/out)
/// or the transport rotates the token. While the app is foregrounded it decrypts
/// each incoming gift wrap and shows a notification for the kinds it surfaces
/// (a DM here; live shares are already drawn by the map's own subscription).
class PushRegistrationBootstrap {
  PushRegistrationBootstrap({
    required this.messaging,
    required this.registrar,
    required this.social,
    required this.notifications,
    required this.strings,
    this.transport = PushTransport.firebase,
    this.serverConfigured = false,
    this.startInForeground = false,
  });

  final PushMessaging messaging;
  final PushRegistrar registrar;
  final SocialService social;
  final PushNotifications notifications;

  /// The localized notification text for the current language, captured when
  /// the controller (re)builds so a language change updates new notifications.
  final PushNotificationStrings strings;

  /// The transport the user selected (Firebase by default).
  final PushTransport transport;

  /// Whether a push backend is configured in this build.
  final bool serverConfigured;

  /// Whether the app already starts in the foreground (opens the server pause
  /// session immediately rather than waiting for the first lifecycle event).
  final bool startInForeground;

  /// The live status shown in settings.
  final ValueNotifier<PushStatus> status = ValueNotifier<PushStatus>(
    const PushStatus(),
  );

  StreamSubscription<String?>? _identitySub;
  StreamSubscription<PushToken>? _tokenSub;
  StreamSubscription<String>? _foregroundSub;
  StreamSubscription<DecryptedPushEvent>? _incomingPushSub;
  StreamSubscription<String>? _foregroundSession;
  bool _started = false;

  /// Whether the app is in the foreground, so the server should pause pushing.
  bool _appForeground = false;

  /// The token the last successful registration used, so a token event that
  /// races the first sync does not register twice.
  String? _registeredToken;

  /// The identity the last [sync] ran for, so the replayed first emission of
  /// [SocialService.identityChanges] does not register twice.
  String? _syncedIdentity;
  bool _hasSynced = false;

  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;
    _update(
      (PushStatus s) => s.copyWith(
        serverConfigured: serverConfigured,
        supported: messaging.isSupported,
        transport: transport,
        clearError: true,
      ),
    );
    await messaging.initialize();
    // Listen for token refreshes *before* the first sync: the stream does not
    // replay, so a token delivered while the sync is still waiting for one
    // would otherwise be dropped and leave the device unregistered.
    _tokenSub = messaging.tokenChanges.listen(_onToken);
    await sync();
    _identitySub = social.identityChanges.listen(_onIdentity);
    _foregroundSub = messaging.foregroundMessages.listen(_onForeground);
    // Gift wraps the app receives on its own relay subscription (the server is
    // paused while foreground) still need to raise notifications.
    _incomingPushSub = social.incomingPushes.listen(
      _onIncomingPush,
      onError: (Object _) {},
    );
    _appForeground = startInForeground;
    await _applyForegroundSession();
  }

  void _onIdentity(String? pubkey) {
    if (_hasSynced && pubkey == _syncedIdentity) {
      return;
    }
    // The foreground session is bound to an identity; re-assert it (or drop it)
    // for the new one.
    unawaited(_applyForegroundSession());
    unawaited(sync());
  }

  Future<void> _onToken(PushToken token) async {
    if (token.transport != transport || !social.isLoggedIn) {
      return;
    }
    if (token.value == _registeredToken) {
      return;
    }
    bool ok = false;
    String? error;
    try {
      ok = await registrar.register(token: token.value, transport: transport);
    } catch (e) {
      error = 'Could not reach the push server ($e).';
    }
    if (ok) {
      _registeredToken = token.value;
    }
    _update(
      (PushStatus s) => s.copyWith(
        hasToken: true,
        registered: ok,
        error: ok ? null : (error ?? 'The server rejected the registration.'),
        clearError: ok,
      ),
    );
  }

  /// Registers when signed in with push enabled; unregisters (and invalidates
  /// the device token) otherwise.
  Future<void> sync() async {
    _syncedIdentity = social.currentUserPubkey;
    _hasSynced = true;
    if (!serverConfigured) {
      _update(
        (PushStatus s) => s.copyWith(registered: false, clearError: true),
      );
      return;
    }
    if (!transport.isEnabled || !social.isLoggedIn) {
      // Signed out: the server cannot be told with a proof, so invalidate the
      // device token instead — the server drops a token it cannot deliver to.
      _registeredToken = null;
      await registrar.unregister();
      await messaging.deleteToken(transport);
      _update(
        (PushStatus s) => s.copyWith(
          hasToken: false,
          registered: false,
          error: transport.isEnabled
              ? 'Sign in to receive notifications.'
              : null,
          clearError: !transport.isEnabled,
        ),
      );
      return;
    }
    final bool granted = await messaging.requestPermission();
    _update((PushStatus s) => s.copyWith(permissionGranted: granted));
    final String? token = await messaging.tokenFor(transport);
    final bool hasToken = token != null && token.isNotEmpty;
    if (!hasToken) {
      // Show *why* there is no token (Firebase misconfigured, no Play services,
      // permission refused, still fetching) rather than a bare "not registered".
      final String reason = !granted
          ? 'Notifications are not allowed in system settings.'
          : messaging.lastError ?? 'Waiting for a device token…';
      _update(
        (PushStatus s) =>
            s.copyWith(hasToken: false, registered: false, error: reason),
      );
      return;
    }
    _update((PushStatus s) => s.copyWith(hasToken: true));
    bool ok = false;
    String? error;
    try {
      ok = await registrar.register(token: token, transport: transport);
    } catch (e) {
      error = 'Could not reach the push server ($e).';
    }
    if (ok) {
      _registeredToken = token;
    }
    _update(
      (PushStatus s) => s.copyWith(
        registered: ok,
        error: ok ? null : (error ?? 'The server rejected the registration.'),
        clearError: ok,
      ),
    );
  }

  /// A foreground push. Both a **direct message** and the **start of a live
  /// share** raise a notification; later live-share updates do not (whether the
  /// app is foreground or waking in the background).
  Future<void> _onForeground(String encryptedEvent) async {
    final DecryptedPushEvent? event = await social.decryptPushEvent(
      encryptedEvent,
    );
    if (event == null) {
      return;
    }
    await _onIncomingPush(event);
  }

  /// Surfaces a decrypted gift wrap the app received itself (its own relay
  /// subscription) as a notification, exactly like a forwarded push would.
  Future<void> _onIncomingPush(DecryptedPushEvent event) async {
    final PushNotificationContent? content = await buildPushNotification(
      social: social,
      kind: event.kind,
      content: event.content,
      senderPubkey: event.senderPubkey,
      strings: strings,
    );
    if (content == null) {
      return;
    }
    await notifications.show(
      id: content.id,
      title: content.title,
      body: content.body,
      payload: content.payload,
    );
  }

  /// Tells the server whether the app is in the **foreground**.
  ///
  /// While it is, the app is receiving gift wraps on its own relay subscription,
  /// so the server pauses forwarding to this identity (a push would only
  /// duplicate). The app keeps the session open with a streaming method; when it
  /// goes to the background, or the connection times out, the server resumes.
  Future<void> setForeground(bool foreground) async {
    if (_appForeground == foreground) {
      return;
    }
    _appForeground = foreground;
    await _applyForegroundSession();
  }

  Future<void> _applyForegroundSession() async {
    await _foregroundSession?.cancel();
    _foregroundSession = null;
    if (!_started ||
        !_appForeground ||
        !serverConfigured ||
        !transport.isEnabled ||
        !social.isLoggedIn) {
      return;
    }
    try {
      final Stream<String> session = await registrar.foreground();
      _foregroundSession = session.listen(
        (String _) {},
        onError: (Object _) {},
        cancelOnError: false,
      );
    } catch (_) {
      // The server will simply keep forwarding; not fatal.
    }
  }

  void _update(PushStatus Function(PushStatus) change) {
    status.value = change(status.value);
  }

  Future<void> dispose() async {
    await _identitySub?.cancel();
    await _tokenSub?.cancel();
    await _foregroundSub?.cancel();
    await _incomingPushSub?.cancel();
    await _foregroundSession?.cancel();
    _identitySub = null;
    _tokenSub = null;
    _foregroundSub = null;
    _incomingPushSub = null;
    _foregroundSession = null;
  }
}

/// Owns the [PushRegistrationBootstrap] and exposes its [PushStatus].
///
/// Kept alive by the map home's `PushNotificationLayer`; rebuilding when the
/// transport preference changes re-syncs against the new transport.
class PushNotificationsController extends Notifier<PushStatus> {
  PushRegistrationBootstrap? _bootstrap;

  /// Last lifecycle state, so a rebuild (transport change) re-opens the
  /// foreground session against the new bootstrap.
  bool _foreground = false;

  @override
  PushStatus build() {
    final AppConfig config = ref.watch(appConfigProvider);
    final PushTransport transport = ref.watch(
      settingsProvider.select((settings) => settings.pushTransport),
    );
    final SocialService social = ref.watch(socialServiceProvider);
    final PushRegistrationBootstrap bootstrap = PushRegistrationBootstrap(
      messaging: ref.watch(pushMessagingProvider),
      registrar: PushRegistrar(
        social: social,
        api: ref.watch(pushRegistrationApiProvider),
        relays: config.liveShareRelays,
      ),
      social: social,
      notifications: ref.watch(pushNotificationsProvider),
      strings: ref.watch(pushNotificationStringsProvider),
      transport: transport,
      serverConfigured: config.hasPushServer,
      startInForeground: _foreground,
    );
    _bootstrap = bootstrap;

    void onStatus() => state = bootstrap.status.value;
    bootstrap.status.addListener(onStatus);
    ref.onDispose(() {
      bootstrap.status.removeListener(onStatus);
      unawaited(bootstrap.dispose());
    });

    unawaited(bootstrap.start().catchError((Object _) {}));
    return bootstrap.status.value;
  }

  /// Persists the transport choice (the provider rebuild re-syncs).
  Future<void> setTransport(PushTransport transport) =>
      ref.read(settingsProvider.notifier).setPushTransport(transport);

  /// Re-runs the registration sync (settings "retry").
  Future<void> refresh() => _bootstrap?.sync() ?? Future<void>.value();

  /// Tells the server whether the app is foreground: while it is, the server
  /// pauses forwarding and the app receives gift wraps itself.
  Future<void> setForeground(bool foreground) {
    _foreground = foreground;
    return _bootstrap?.setForeground(foreground) ?? Future<void>.value();
  }
}

/// The localized notification text for the active language.
///
/// Selects only the language, so changing an unrelated setting (theme, units)
/// does not rebuild the push bootstrap and re-register the device.
final Provider<PushNotificationStrings> pushNotificationStringsProvider =
    Provider<PushNotificationStrings>((Ref ref) {
      final AppLanguage language = ref.watch(
        settingsProvider.select((AppSettings settings) => settings.language),
      );
      final String code = resolveAppLanguageCode(
        language,
        PlatformDispatcher.instance.locales.map((Locale l) => l.languageCode),
      );
      return PushNotificationStrings(
        liveShareSharing: localizationsForLanguageCode(code)
            .pushLiveShareSharing,
      );
    });

final NotifierProvider<PushNotificationsController, PushStatus>
pushStatusProvider = NotifierProvider<PushNotificationsController, PushStatus>(
  PushNotificationsController.new,
);
