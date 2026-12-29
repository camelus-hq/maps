import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:http/http.dart' as http;
import 'package:maps_api_client/maps_api_client.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk_flutter/ndk_flutter.dart';

import '../control/assistant_tools.dart';
import '../control/mcp/mcp_server.dart';
import '../control/registry_control_client.dart';
import '../core/config/app_config.dart';
import '../data/ai/http_speech_model_store.dart';
import '../data/ai/openai_compatible_assistant_service.dart';
import '../data/ai/platform_speech_engine.dart';
import '../data/ai/platform_speech_to_text_service.dart';
import '../data/http/api_key_client.dart';
import '../data/local/database/database_live_share_preferences.dart';
import '../data/local/database/database_place_visits_repository.dart';
import '../data/local/database/database_places_repository.dart';
import '../data/local/database/database_route_preferences.dart';
import '../data/local/database/database_trips_repository.dart';
import '../data/local/local_settings_repository.dart';
import '../data/local/prefs_live_share_store.dart';
import '../data/location/geolocator_location_service.dart';
import '../data/mapbox/mapbox_map_service.dart';
import '../data/mapbox/mapbox_map_view.dart';
import '../data/mapbox/mapbox_search_service.dart';
import '../data/nostr/ndk_anonymous_identity.dart';
import '../data/nostr/ndk_feedback_service.dart';
import '../data/nostr/ndk_review_service.dart';
import '../data/nostr/ndk_social_service.dart';
import '../data/notifications/firebase_push_messaging.dart';
import '../data/notifications/local_live_share_notifications.dart';
import '../data/notifications/local_navigation_notifications.dart';
import '../data/notifications/local_push_notifications.dart';
import '../data/notifications/push_registrar.dart';
import '../data/osm/osm_search_service.dart';
import '../data/osm/overpass_area_outline_source.dart';
import '../data/osm/overpass_place_source.dart';
import '../data/platform/url_launcher_external_actions.dart';
import '../data/transitous/transitous_transit_routing_service.dart';
import '../data/update/android_app_installer.dart';
import '../data/update/http_release_source.dart';
import '../data/update/package_info_app_version_source.dart';
import '../data/valhalla/valhalla_routing_service.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/camera.dart';
import '../domain/ports/app_database.dart';
import '../domain/ports/location_service.dart';
import '../domain/ports/search_service.dart';
import '../state/commands/commands_provider.dart';
import '../state/config.dart';
import '../state/map_startup.dart';
import '../state/map_view.dart';
import '../state/ports.dart';
import '../state/screenshot.dart';
import '../state/settings.dart';
import '../state/social.dart';

/// Builds the [ProviderScope] overrides that select real backends.
///
/// With no `--dart-define` secrets everything runs on the keyless fakes in
/// `lib/state/ports.dart`. The map adapter is wired when a Mapbox token is
/// present; search defaults to the Camelus service set (falling back to
/// key-less OpenStreetMap when no Camelus key is set, and to Mapbox when the
/// user picks it); Valhalla joins in M4. [ndk] and [ndkFlutter] are created once
/// at bootstrap and wire the live-share backend.
List<Override> buildAppOverrides(
  AppConfig config, {
  Ndk? ndk,
  NdkFlutter? ndkFlutter,
  AppDatabase? database,
  LocationService? locationService,
  Camera initialCamera = germanyCamera,
}) {
  final List<Override> overrides = <Override>[
    appConfigProvider.overrideWithValue(config),
    // The local database (metrics + most settings) opened by
    // `openAppDatabaseSafely()` at bootstrap. When absent (tests, or a fallback
    // run) the keyless in-memory default in `lib/state/ports.dart` is used.
    if (database != null)
      appDatabaseProvider.overrideWith((Ref ref) {
        ref.onDispose(database.close);
        return database;
      }),
    // Local persistence (recent searches, home/work, bookmarks) shares the
    // local database opened by `openAppDatabaseSafely()` at bootstrap.
    placesRepositoryProvider.overrideWith(
      (Ref ref) =>
          DatabasePlacesRepository(database: ref.watch(appDatabaseProvider)),
    ),
    // Recorded trips share the same local database, under the `trips.recent`
    // key.
    tripsRepositoryProvider.overrideWith(
      (Ref ref) =>
          DatabaseTripsRepository(database: ref.watch(appDatabaseProvider)),
    ),
    // Pending place visits (for a next-launch review prompt) and the locally
    // remembered reviewed place keys share the same database, under the
    // `visits.*` keys.
    placeVisitsRepositoryProvider.overrideWith(
      (Ref ref) => DatabasePlaceVisitsRepository(
        database: ref.watch(appDatabaseProvider),
      ),
    ),
    settingsRepositoryProvider.overrideWith(
      (Ref ref) =>
          LocalSettingsRepository(database: ref.watch(appDatabaseProvider)),
    ),
    // The voice assistant. Its model backend is any OpenAI-compatible chat
    // endpoint the user configured (the adapter is inert until one is set); its
    // tools are the app's own MCP server, reached in-process, so a spoken
    // request lands on the same commands a tap takes. The keyless default stays
    // the in-memory fake for tests and token-less runs.
    assistantServiceProvider.overrideWith((Ref ref) {
      final http.Client client = http.Client();
      ref.onDispose(client.close);
      return OpenAiCompatibleAssistantService(client: client);
    }),
    assistantToolsProvider.overrideWith(
      (Ref ref) => McpAssistantTools(
        McpServer(
          control: RegistryControlClient(ref.watch(commandRegistryProvider)),
        ),
      ),
    ),
    // On-device speech-to-text (Fluid Speech Mini, GGUF, under parakeet.cpp):
    // the runtime/permission probe, the resumable model download into app
    // storage, and the recogniser that loads the installed file. Where the
    // native binding is absent each reports itself unavailable/unknown and the
    // assistant stays usable by typing.
    speechEngineProvider.overrideWith((Ref ref) => PlatformSpeechEngine()),
    speechModelStoreProvider.overrideWith((Ref ref) {
      final http.Client client = http.Client();
      ref.onDispose(client.close);
      return HttpSpeechModelStore(client: client, url: config.speechModelUrl);
    }),
    speechToTextProvider.overrideWith(
      (Ref ref) => PlatformSpeechToTextService(
        store: ref.watch(speechModelStoreProvider),
        engine: ref.watch(speechEngineProvider),
        audioFile: config.speechAudioFile,
      ),
    ),
    // Live location: the outgoing-session store and the ongoing notification
    // (posted as a location foreground-service notification so a share keeps
    // publishing with the app backgrounded).
    liveShareStoreProvider.overrideWith((Ref ref) => PrefsLiveShareStore()),
    // The last-used share choices (who + how long) live in the app database so
    // the share sheet can pre-select them on the next open.
    liveSharePreferencesProvider.overrideWith(
      (Ref ref) => DatabaseLiveSharePreferences(
        database: ref.watch(appDatabaseProvider),
      ),
    ),
    // The last-used bike/walk routing options live in the app database so the
    // panels reopen where the user left them after a restart.
    routePreferencesProvider.overrideWith(
      (Ref ref) =>
          DatabaseRoutePreferences(database: ref.watch(appDatabaseProvider)),
    ),
    liveShareNotificationsProvider.overrideWith(
      (Ref ref) => LocalLiveShareNotifications(),
    ),
    // Turn-by-turn guidance's ongoing notice with a progress bar + "Exit"
    // action, posted as a location foreground-service notification so guidance
    // keeps updating with the app backgrounded.
    navigationNotificationsProvider.overrideWith(
      (Ref ref) => LocalNavigationNotifications(),
    ),
    // Push (FCM) against the configured Serverpod backend. The default is
    // `https://api.map.camelus.app`; keyless fakes remain available for builds
    // that explicitly set an empty push URL.
    if (!kIsWeb && config.hasPushServer) ...<Override>[
      pushMessagingProvider.overrideWith((Ref ref) {
        final FirebasePushMessaging messaging = FirebasePushMessaging();
        ref.onDispose(() => unawaited(messaging.dispose()));
        return messaging;
      }),
      pushRegistrationApiProvider.overrideWith((Ref ref) {
        final Client serverpod = Client(config.pushServerUrl);
        ref.onDispose(serverpod.close);
        return ServerpodPushRegistrationApi(serverpod);
      }),
      pushNotificationsProvider.overrideWith(
        (Ref ref) => const LocalPushNotifications(),
      ),
    ],
    // Device location (GNSS) behind the port; degrades gracefully without
    // permission, so keyless/test runs still use the fake default.
    locationServiceProvider.overrideWith(
      (Ref ref) => locationService ?? GeolocatorLocationService(),
    ),
    // OpenStreetMap element lookup (Overpass). Public HTTP with no key by
    // default; with the Camelus provider selected it points at
    // `overpass.map.camelus.app` and carries the API key. Requests are cached
    // and spaced per the public policy.
    osmPlaceSourceProvider.overrideWith((Ref ref) {
      final bool camelus = _camelusSelected(ref, config);
      return OverpassPlaceSource(
        client: _httpClient(ref, apiKey: camelus ? config.camelusApiToken : ''),
        baseUrl: camelus
            ? config.camelusOverpassBaseUrl
            : config.overpassBaseUrl,
        userAgent: config.searchUserAgent,
        minInterval: const Duration(seconds: 1),
      );
    }),
    // The exact boundary of a selected area result (a city, region or street),
    // fetched from OpenStreetMap through the same Overpass host. Only queried
    // when the result carries an OSM id (the OSM/Camelus backends); a Mapbox
    // result id is not an OSM reference, so the highlight keeps the geocoder's
    // coarse rectangle.
    areaOutlineSourceProvider.overrideWith((Ref ref) {
      final bool camelus = _camelusSelected(ref, config);
      return OverpassAreaOutlineSource(
        client: _httpClient(ref, apiKey: camelus ? config.camelusApiToken : ''),
        baseUrl: camelus
            ? config.camelusOverpassBaseUrl
            : config.overpassBaseUrl,
        userAgent: config.searchUserAgent,
        minInterval: const Duration(seconds: 1),
      );
    }),
    // Handing a place's contact details to the device (dial / e-mail / website).
    // No key, so it is wired for every build.
    externalActionsProvider.overrideWith(
      (Ref ref) => const UrlLauncherExternalActions(),
    ),
    // Search runs on whichever backend the user picked in settings (Camelus by
    // default). All adapters sit behind the same port, so the choice is one
    // provider rebuild; OpenStreetMap (Photon + Overpass) needs no key, so it
    // stays available even without a Mapbox or Camelus token.
    searchServiceProvider.overrideWith(
      (Ref ref) => buildSearchService(ref, config),
    ),
    // Public-transport planning (MOTIS). Transitous by default (a key-less
    // community instance); with the Camelus provider selected it points at
    // `transit.map.camelus.app` and carries the API key.
    transitRoutingServiceProvider.overrideWith((Ref ref) {
      final bool camelus = _camelusSelected(ref, config);
      return TransitousTransitRoutingService(
        client: _httpClient(ref, apiKey: camelus ? config.camelusApiToken : ''),
        baseUrl: camelus ? config.camelusTransitBaseUrl : config.transitBaseUrl,
        userAgent: config.transitUserAgent,
      );
    }),
    // Self-update: the installed version comes from the platform metadata (on
    // every platform, so the settings screen can show it), while the release
    // manifest and the download are **Android-only** — the self-updater
    // installs an APK, which iOS/the web cannot do (the stores handle updates
    // there). On other platforms the keyless defaults advertise no release, so
    // no update prompt ever appears.
    //
    // It is also **flavor-gated**: only the `direct` flavor (signed with the
    // app's own key, see `AppConfig.hasSelfUpdate`) checks the self-hosted
    // manifest; the `play` flavor updates through Google Play and stays out of
    // it. Without the wiring the keyless default advertises no release.
    appVersionSourceProvider.overrideWith(
      (Ref ref) => const PackageInfoAppVersionSource(),
    ),
    if (_supportsSelfUpdate && config.hasSelfUpdate) ...<Override>[
      releaseSourceProvider.overrideWith((Ref ref) {
        final http.Client client = http.Client();
        ref.onDispose(client.close);
        return HttpReleaseSource(
          client: client,
          manifestUrl: config.updateManifestUrl,
        );
      }),
      appInstallerProvider.overrideWith((Ref ref) {
        final http.Client client = http.Client();
        ref.onDispose(client.close);
        return AndroidAppInstaller(client: client);
      }),
    ],
  ];

  if (ndk != null && ndkFlutter != null) {
    final NdkSocialService social = NdkSocialService(
      ndk: ndk,
      ndkFlutter: ndkFlutter,
      relays: config.liveShareRelays,
      blossomServers: config.blossomServers,
    );
    final NdkReviewService reviews = NdkReviewService(
      ndk: ndk,
      relays: config.reviewRelays,
      blossomServers: config.blossomServers,
    );
    overrides
      ..add(
        socialServiceProvider.overrideWith((Ref ref) {
          ref.onDispose(() => unawaited(social.dispose()));
          return social;
        }),
      )
      ..add(reviewServiceProvider.overrideWithValue(reviews))
      // The persistent anonymous identity lives in the local database, so it is
      // generated once and reused for every anonymous action (feedback now).
      ..add(
        anonymousIdentityProvider.overrideWith(
          (Ref ref) =>
              NdkAnonymousIdentity(database: ref.watch(appDatabaseProvider)),
        ),
      )
      // Feedback uses the signed-in account when there is one and the anonymous
      // identity otherwise. Built lazily so it can read the two providers.
      ..add(
        feedbackServiceProvider.overrideWith((Ref ref) {
          return NdkFeedbackService(
            ndk: ndk,
            recipientPubkey: config.feedbackPubkey,
            anonymousIdentity: ref.watch(anonymousIdentityProvider),
            // The proven live-share relays: they accept gift wraps. (See the
            // NdkFeedbackService default, which is only used when no relays are
            // passed.)
            relays: config.liveShareRelays,
            blossomServers: config.blossomServers,
          );
        }),
      )
      ..add(ndkFlutterProvider.overrideWithValue(ndkFlutter));
  }

  if (config.hasMapboxToken) {
    final MapboxMapService mapService = MapboxMapService(
      accessToken: config.mapboxAccessToken,
      styleUri: config.mapStyleUrl,
      initialCamera: initialCamera,
    );
    unawaited(mapService.initialize());
    overrides
      ..add(
        mapServiceProvider.overrideWith((Ref ref) {
          ref.onDispose(mapService.dispose);
          return mapService;
        }),
      )
      ..add(
        mapViewBuilderProvider.overrideWithValue(
          (BuildContext context) => MapboxMapView(service: mapService),
        ),
      )
      // Lets a screenshot composite the live map into the platform-view hole.
      ..add(mapSnapshotProvider.overrideWithValue(mapService.snapshotPng));
  }

  // Valhalla is wired when a `VALHALLA_URL` is configured, or via the Camelus
  // provider (which bundles a Valhalla router behind the API key).
  if (config.hasValhallaEndpoint || config.hasCamelusToken) {
    overrides.add(
      routingServiceProvider.overrideWith((Ref ref) {
        final bool camelus = _camelusSelected(ref, config);
        return ValhallaRoutingService(
          client: _httpClient(
            ref,
            apiKey: camelus ? config.camelusApiToken : '',
          ),
          baseUrl: camelus
              ? config.camelusValhallaBaseUrl
              : config.valhallaBaseUrl,
          language: ref.watch(activeLanguageCodeProvider),
        );
      }),
    );
  }

  return overrides;
}

/// Whether the platform can run the in-app self-updater at all: it downloads
/// and installs an APK, which only Android supports. Callers combine this with
/// `AppConfig.hasSelfUpdate` (only the `direct` flavor). iOS and the web get the
/// keyless default (no advertised release), so no Android update prompt shows
/// there.
bool get _supportsSelfUpdate =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Whether the Camelus service set is selected **and** has a key, so callers
/// only redirect to `*.map.camelus.app` when it can actually authenticate.
bool _camelusSelected(Ref ref, AppConfig config) =>
    config.hasCamelusToken &&
    ref.watch(searchBackendProvider) == SearchBackend.camelus;

/// An `http.Client`, wrapped to carry the API key when [apiKey] is set. The
/// wrapper is disposed with the provider that created it.
http.Client _httpClient(Ref ref, {String apiKey = ''}) {
  final http.Client inner = http.Client();
  ref.onDispose(inner.close);
  return apiKey.isEmpty ? inner : ApiKeyClient(inner, apiKey: apiKey);
}

/// Builds the [SearchService] for the backend selected in settings.
///
/// [SearchBackend.mapbox] needs an access token and [SearchBackend.camelus]
/// needs an API key: without one the choice falls back to OpenStreetMap
/// (Photon + Overpass), which is key-less, so search keeps working in a
/// token-less development run. The provider rebuilds when the setting changes,
/// so switching takes effect on the next query with no restart and no widget
/// changes.
SearchService buildSearchService(Ref ref, AppConfig config) {
  final SearchBackend requested = ref.watch(searchBackendProvider);
  final String language = ref.watch(activeLanguageCodeProvider);
  final SearchBackend backend = switch (requested) {
    SearchBackend.mapbox when !config.hasMapboxToken =>
      SearchBackend.openstreetmap,
    SearchBackend.camelus when !config.hasCamelusToken =>
      SearchBackend.openstreetmap,
    _ => requested,
  };

  switch (backend) {
    case SearchBackend.mapbox:
      return MapboxSearchService(
        client: _httpClient(ref),
        accessToken: config.mapboxAccessToken,
        language: language,
      );
    case SearchBackend.camelus:
      // The Camelus service set: Photon + Overpass here, and the same host/key
      // drives routing, transit and place lookup (see `buildAppOverrides`).
      return OsmSearchService(
        client: _httpClient(ref, apiKey: config.camelusApiToken),
        photonBaseUrl: config.camelusPhotonBaseUrl,
        overpassBaseUrl: config.camelusOverpassBaseUrl,
        userAgent: config.searchUserAgent,
        language: language,
      );
    case SearchBackend.openstreetmap:
      return OsmSearchService(
        client: _httpClient(ref),
        photonBaseUrl: config.photonBaseUrl,
        overpassBaseUrl: config.overpassBaseUrl,
        userAgent: config.searchUserAgent,
        language: language,
      );
  }
}
