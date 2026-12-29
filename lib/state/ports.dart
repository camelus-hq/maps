import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fakes/fake_anonymous_identity.dart';
import '../data/fakes/fake_app_installer.dart';
import '../data/fakes/fake_app_version_source.dart';
import '../data/fakes/fake_area_outline_source.dart';
import '../data/fakes/fake_assistant_service.dart';
import '../data/fakes/fake_assistant_tools.dart';
import '../data/fakes/fake_external_actions.dart';
import '../data/fakes/fake_feedback_service.dart';
import '../data/fakes/fake_live_share_notifications.dart';
import '../data/fakes/fake_live_share_preferences.dart';
import '../data/fakes/fake_live_share_store.dart';
import '../data/fakes/fake_location_service.dart';
import '../data/fakes/fake_map_service.dart';
import '../data/fakes/fake_navigation_notifications.dart';
import '../data/fakes/fake_osm_place_source.dart';
import '../data/fakes/fake_place_visits_repository.dart';
import '../data/fakes/fake_places_repository.dart';
import '../data/fakes/fake_push_messaging.dart';
import '../data/fakes/fake_push_notifications.dart';
import '../data/fakes/fake_push_registration_api.dart';
import '../data/fakes/fake_release_source.dart';
import '../data/fakes/fake_review_service.dart';
import '../data/fakes/fake_route_preferences.dart';
import '../data/fakes/fake_routing_service.dart';
import '../data/fakes/fake_search_service.dart';
import '../data/fakes/fake_settings_repository.dart';
import '../data/fakes/fake_social_service.dart';
import '../data/fakes/fake_speech_engine.dart';
import '../data/fakes/fake_speech_model_store.dart';
import '../data/fakes/fake_speech_to_text_service.dart';
import '../data/fakes/fake_transit_routing_service.dart';
import '../data/fakes/fake_trips_repository.dart';
import '../data/fakes/in_memory_app_database.dart';
import '../data/notifications/push_registrar.dart';
import '../domain/ports/anonymous_identity.dart';
import '../domain/ports/app_database.dart';
import '../domain/ports/app_installer.dart';
import '../domain/ports/app_version_source.dart';
import '../domain/ports/area_outline_source.dart';
import '../domain/ports/assistant_service.dart';
import '../domain/ports/assistant_tools.dart';
import '../domain/ports/external_actions.dart';
import '../domain/ports/feedback_service.dart';
import '../domain/ports/live_share_notifications.dart';
import '../domain/ports/live_share_preferences.dart';
import '../domain/ports/live_share_store.dart';
import '../domain/ports/location_service.dart';
import '../domain/ports/map_service.dart';
import '../domain/ports/navigation_notifications.dart';
import '../domain/ports/osm_place_source.dart';
import '../domain/ports/place_visits_repository.dart';
import '../domain/ports/places_repository.dart';
import '../domain/ports/push_messaging.dart';
import '../domain/ports/push_notifications.dart';
import '../domain/ports/release_source.dart';
import '../domain/ports/review_service.dart';
import '../domain/ports/route_preferences.dart';
import '../domain/ports/routing_service.dart';
import '../domain/ports/search_service.dart';
import '../domain/ports/settings_repository.dart';
import '../domain/ports/social_service.dart';
import '../domain/ports/speech_engine.dart';
import '../domain/ports/speech_model_store.dart';
import '../domain/ports/speech_to_text.dart';
import '../domain/ports/transit_routing_service.dart';
import '../domain/ports/trips_repository.dart';

/// Port providers.
///
/// Defaults are keyless in-memory fakes so the app always runs. `lib/app/di.dart`
/// overrides them with real adapters (Mapbox/Valhalla/…) when configured; tests
/// override them with fakes or stubs. No widget or notifier changes when a
/// backend changes.
/// Override the wall clock in tests that render time-dependent UI.
final Provider<DateTime Function()> nowProvider = Provider<DateTime Function()>(
  (Ref ref) => DateTime.now,
);

final Provider<MapService> mapServiceProvider = Provider<MapService>((Ref ref) {
  final FakeMapService service = FakeMapService();
  ref.onDispose(service.dispose);
  return service;
});

final Provider<RoutingService> routingServiceProvider =
    Provider<RoutingService>((Ref ref) => const FakeRoutingService());

/// The last-used bike/walk cost options, so they survive an app restart. The
/// keyless/test default keeps them in memory; `lib/app/di.dart` swaps in the
/// database-backed adapter once the app database is open.
final Provider<RoutePreferences> routePreferencesProvider =
    Provider<RoutePreferences>((Ref ref) => FakeRoutePreferences());

/// Public-transport journeys (Transitous/MOTIS behind the port). The keyless
/// default is a deterministic in-memory fake; `lib/app/di.dart` swaps in the
/// real planner. Swapping the provider is a one-line change here.
final Provider<TransitRoutingService> transitRoutingServiceProvider =
    Provider<TransitRoutingService>((Ref ref) => FakeTransitRoutingService());

final Provider<SearchService> searchServiceProvider = Provider<SearchService>(
  (Ref ref) => const FakeSearchService(),
);

/// Draws the outline of an area search result (a region, city or street). The
/// keyless default draws the geocoder's coarse rectangle; `lib/app/di.dart`
/// wires the real OpenStreetMap boundary lookup for the OSM/Camelus backends.
final Provider<AreaOutlineSource> areaOutlineSourceProvider =
    Provider<AreaOutlineSource>((Ref ref) => const FakeAreaOutlineSource());

final Provider<LocationService> locationServiceProvider =
    Provider<LocationService>((Ref ref) => const FakeLocationService());

final Provider<PlacesRepository> placesRepositoryProvider =
    Provider<PlacesRepository>((Ref ref) => FakePlacesRepository());

/// Recorded trips (the breadcrumb paths travelled during guidance). The keyless
/// default keeps them in memory; `lib/app/di.dart` swaps in the database-backed
/// adapter once the app database is open.
final Provider<TripsRepository> tripsRepositoryProvider =
    Provider<TripsRepository>((Ref ref) => FakeTripsRepository());

/// Pending place visits (so a review can be offered on the next launch) and the
/// place keys the user has reviewed. The keyless default keeps them in memory;
/// `lib/app/di.dart` swaps in the database-backed adapter once the app database
/// is open.
final Provider<PlaceVisitsRepository> placeVisitsRepositoryProvider =
    Provider<PlaceVisitsRepository>((Ref ref) => FakePlaceVisitsRepository());

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) => FakeSettingsRepository());

/// The local app database (metrics + settings) behind the [AppDatabase] port.
///
/// The keyless/test default is an in-memory store; `lib/app/di.dart` swaps in
/// the platform adapter (ObjectBox on native, drift on the web) once opened at
/// bootstrap.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((
  Ref ref,
) {
  final InMemoryAppDatabase database = InMemoryAppDatabase();
  ref.onDispose(database.close);
  return database;
});

final Provider<SocialService> socialServiceProvider = Provider<SocialService>((
  Ref ref,
) {
  // The keyless default starts signed in as a demo identity but with nobody
  // live — an honest empty state. `social.simulate.friendLocation` (below) or
  // a real share fills it in.
  final FakeSocialService service = FakeSocialService();
  ref.onDispose(service.dispose);
  return service;
});

/// In-app feedback (private NIP-17 messages + an encrypted screenshot). The
/// keyless default records what would be sent; `lib/app/di.dart` swaps in the
/// NDK adapter when a Nostr client and a recipient are configured.
final Provider<FeedbackService> feedbackServiceProvider =
    Provider<FeedbackService>((Ref ref) => FakeFeedbackService());

/// The app's persistent, anonymous Nostr identity, used when a feature needs to
/// sign without a user account (feedback first). The keyless/test default is an
/// in-memory fake that generates a real key pair; `lib/app/di.dart` swaps in the
/// database-backed adapter so the identity survives restarts.
final Provider<AnonymousIdentity> anonymousIdentityProvider =
    Provider<AnonymousIdentity>((Ref ref) => FakeAnonymousIdentity());

/// Receives push over FCM. The keyless default is an in-memory
/// fake; `lib/app/di.dart` swaps in the Firebase adapter when a backend is
/// configured. See `lib/data/notifications/`.
final Provider<PushMessaging> pushMessagingProvider = Provider<PushMessaging>((
  Ref ref,
) {
  final FakePushMessaging fake = FakePushMessaging();
  ref.onDispose(fake.dispose);
  return fake;
});

/// The server side of push registration (the Serverpod `push` endpoint). The
/// keyless default accepts and records registrations; `lib/app/di.dart` swaps in
/// the generated-client adapter when a push server URL is configured.
final Provider<PushRegistrationApi> pushRegistrationApiProvider =
    Provider<PushRegistrationApi>((Ref ref) => FakePushRegistrationApi());

/// Shows a local notification for a decrypted push. The keyless default records
/// it; `lib/app/di.dart` swaps in the native plugin when a backend is set.
final Provider<PushNotifications> pushNotificationsProvider =
    Provider<PushNotifications>((Ref ref) => FakePushNotifications());

final Provider<LiveShareStore> liveShareStoreProvider =
    Provider<LiveShareStore>((Ref ref) => FakeLiveShareStore());

/// Remembers the last live-share choices (recipients + duration). The keyless
/// default keeps them in memory; `lib/app/di.dart` swaps in the database-backed
/// adapter once the app database is open.
final Provider<LiveSharePreferences> liveSharePreferencesProvider =
    Provider<LiveSharePreferences>((Ref ref) => FakeLiveSharePreferences());

/// Place reviews (Nostr kind 31987) and Blossom photo uploads. The keyless
/// default is a seeded in-memory fake; `lib/app/di.dart` swaps in the NDK
/// adapter when a Nostr client is available.
final Provider<ReviewService> reviewServiceProvider = Provider<ReviewService>(
  (Ref ref) => FakeReviewService(),
);

/// OpenStreetMap element lookup, used to put a real name on a place we only
/// know from a review's key. The keyless default resolves nothing (the app
/// falls back to the raw reference); `lib/app/di.dart` wires the real lookup.
final Provider<OsmPlaceSource> osmPlaceSourceProvider =
    Provider<OsmPlaceSource>((Ref ref) => FakeOsmPlaceSource());

/// The ongoing (foreground-service) notification shown while a live share
/// runs. The keyless default records calls instead of drawing anything;
/// `lib/app/di.dart` wires the native Android adapter.
final Provider<LiveShareNotifications> liveShareNotificationsProvider =
    Provider<LiveShareNotifications>((Ref ref) => FakeLiveShareNotifications());

/// The ongoing (foreground-service) notification shown while turn-by-turn
/// guidance runs. The keyless default records calls instead of drawing
/// anything; `lib/app/di.dart` wires the native Android adapter.
final Provider<NavigationNotifications> navigationNotificationsProvider =
    Provider<NavigationNotifications>(
      (Ref ref) => FakeNavigationNotifications(),
    );

/// Opens the device's own apps for a place's contact details (dial, e-mail,
/// website). The keyless/test default records the request instead of leaving
/// the app; `lib/app/di.dart` wires the real launcher.
final Provider<ExternalActions> externalActionsProvider =
    Provider<ExternalActions>((Ref ref) => FakeExternalActions());

/// Reads the installed app version (platform package metadata). The keyless
/// default reports a fixed version; `lib/app/di.dart` wires `package_info_plus`.
final Provider<AppVersionSource> appVersionSourceProvider =
    Provider<AppVersionSource>((Ref ref) => FakeAppVersionSource());

/// Fetches the latest release from the update manifest. The keyless default
/// advertises **no** release, so no prompt appears without configuration;
/// `lib/app/di.dart` wires the HTTP manifest.
final Provider<ReleaseSource> releaseSourceProvider = Provider<ReleaseSource>(
  (Ref ref) => FakeReleaseSource(),
);

/// Downloads and installs a release APK. The keyless/test default records the
/// request instead of installing; `lib/app/di.dart` wires the Android installer.
final Provider<AppInstaller> appInstallerProvider = Provider<AppInstaller>(
  (Ref ref) => FakeAppInstaller(),
);

/// The voice assistant's model backend (an OpenAI-compatible chat endpoint).
/// The keyless/test default echoes the last message; `lib/app/di.dart` swaps in
/// the real HTTP adapter when a provider is configured in settings.
final Provider<AssistantService> assistantServiceProvider =
    Provider<AssistantService>((Ref ref) => FakeAssistantService());

/// The tools the assistant drives the app with — the app's own MCP server,
/// reached in-process. The keyless/test default is an in-memory fake;
/// `lib/app/di.dart` swaps in the MCP-backed runner.
final Provider<AssistantTools> assistantToolsProvider =
    Provider<AssistantTools>((Ref ref) => FakeAssistantTools());

/// Turns microphone audio into text for the assistant. The keyless/test default
/// reports **unavailable** (so the assistant stays type-only); `lib/app/di.dart`
/// swaps in the on-device Fluid Speech Mini adapter.
final Provider<SpeechToTextService> speechToTextProvider =
    Provider<SpeechToTextService>((Ref ref) => FakeSpeechToTextService());

/// The on-device recogniser runtime / permissions / free space probe behind the
/// voice preflight. The keyless/test default answers "unknown" for everything;
/// `lib/app/di.dart` swaps in the platform-channel adapter.
final Provider<SpeechEngine> speechEngineProvider = Provider<SpeechEngine>(
  (Ref ref) => FakeSpeechEngine(),
);

/// Owns the speech model file (download/resume/remove). The keyless/test default
/// is in-memory; `lib/app/di.dart` swaps in the HTTP + app-directory store.
final Provider<SpeechModelStore> speechModelStoreProvider =
    Provider<SpeechModelStore>((Ref ref) => FakeSpeechModelStore());
