import 'ai_provider.dart';
import 'place_category.dart';
import 'push.dart';

/// User-selectable app settings (our own options; persisted locally).
enum DistanceUnit { metric, imperial }

/// The choices offered for "how many recent trips to keep" (the oldest are
/// dropped automatically once the limit is reached).
///
/// `0` means **off**: nothing new is recorded. Existing trips are kept, so the
/// user can turn recording back on without losing their history.
const List<int> recentTripsLimits = <int>[0, 10, 20, 50];

/// The default keep-limit when the setting has never been written. Also the
/// value the "turn recording back on" action restores.
const int defaultRecentTripsLimit = 20;

/// Snaps an arbitrary limit to one of [recentTripsLimits], so a hand-edited
/// store or a renamed value can never leave the setting out of range.
int sanitizeRecentTripsLimit(int? value) {
  for (final int allowed in recentTripsLimits) {
    if (allowed == value) {
      return allowed;
    }
  }
  return defaultRecentTripsLimit;
}

/// Theme preference, mapped to Flutter's `ThemeMode` in the app layer.
enum AppThemeMode { system, light, dark }

/// The language the app's interface is shown in.
///
/// [system] follows the device language, falling back to English when the
/// device language is not one of the supported ones. The rest force a specific
/// language regardless of the device. [code] is the ISO-639-1 code handed to the
/// map, routing and search services so their *content* (map labels, turn-by-turn
/// instructions, place names) follows the same choice.
enum AppLanguage {
  system(null),
  english('en'),
  german('de'),
  polish('pl');

  const AppLanguage(this.code);

  /// The ISO-639-1 code, or `null` for [system] (resolved from the device at
  /// runtime).
  final String? code;
}

/// The supported interface languages, in the order they appear in settings.
const List<AppLanguage> supportedAppLanguages = <AppLanguage>[
  AppLanguage.system,
  AppLanguage.english,
  AppLanguage.german,
  AppLanguage.polish,
];

/// The language codes we support (ISO-639-1), for resolving a device locale.
const Set<String> supportedLanguageCodes = <String>{'en', 'de', 'pl'};

/// The default language when the setting has never been written: follow the
/// device, falling back to English.
const AppLanguage defaultAppLanguage = AppLanguage.system;

/// Resolves the language code to use for the UI and for map/routing/search
/// content. An explicit [selected] language wins; [system] picks the first
/// device language we support and otherwise falls back to English.
String resolveAppLanguageCode(
  AppLanguage selected,
  Iterable<String> deviceLanguageCodes,
) {
  final String? explicit = selected.code;
  if (explicit != null) {
    return explicit;
  }
  for (final String code in deviceLanguageCodes) {
    final String normalized = code.toLowerCase();
    if (supportedLanguageCodes.contains(normalized)) {
      return normalized;
    }
  }
  return 'en';
}

/// Resolves a stored language name, tolerating a hand-edited store or schema
/// drift by falling back to [defaultAppLanguage].
AppLanguage appLanguageFromStorage(String? name) =>
    AppLanguage.values.firstWhere(
      (AppLanguage language) => language.name == name,
      orElse: () => defaultAppLanguage,
    );

/// Which hosted service powers search and category browse.
///
/// All sit behind the `SearchService` port, so switching changes nothing in
/// the UI or the domain:
/// * [mapbox] — Mapbox Geocoding (autocomplete) + Search Box (POI categories);
///   needs an access token. Its category index only covers a small canonical
///   set, so browsing an amenity it does not index is an error.
/// * [openstreetmap] — Photon (autocomplete/free-text) + Overpass (POIs), both
///   key-less community services over OpenStreetMap data.
/// * [camelus] — the Camelus map services: Photon, Overpass,
///   Valhalla and MOTIS behind one API key. Selecting it also routes
///   directions, transit and place lookups through camelus.app.
enum SearchBackend { mapbox, openstreetmap, camelus }

class AppSettings {
  const AppSettings({
    this.unit = DistanceUnit.metric,
    this.theme = AppThemeMode.system,
    this.language = defaultAppLanguage,
    this.showOsmTags = false,
    this.searchBackend = SearchBackend.mapbox,
    this.pinnedCategoryIds = defaultPinnedCategoryIds,
    this.pushTransport = PushTransport.firebase,
    this.recentTripsLimit = defaultRecentTripsLimit,
    this.controlServerEnabled = false,
    this.controlServerToken = '',
    this.aiProvider = const AiProviderConfig(),
  });

  final DistanceUnit unit;
  final AppThemeMode theme;

  /// The interface language (and the language sent to map/routing/search).
  final AppLanguage language;

  /// Developer option: list every OpenStreetMap tag on the place sheet.
  final bool showOsmTags;

  /// The selected search provider.
  final SearchBackend searchBackend;

  /// The category ids pinned to the chip row under the search bar, in order.
  final List<String> pinnedCategoryIds;

  /// How push notifications reach this device (Firebase by default; `off`
  /// disables push).
  final PushTransport pushTransport;

  /// How many recorded trips to keep; the oldest are deleted when the limit is
  /// reached. One of [recentTripsLimits]; `0` disables recording entirely.
  final int recentTripsLimit;

  /// Whether the localhost JSON-lines control channel / MCP server runs.
  ///
  /// Off by default. When on, the app binds a TCP server on `127.0.0.1` so
  /// agents and tools can drive every command (see `docs/mcp.md`). It is only
  /// started while this is on, so the app stays lightweight otherwise; it is
  /// never reachable from outside the device.
  final bool controlServerEnabled;

  /// The shared secret the control surface requires when it is enabled by this
  /// setting (a release build always does, over the LAN).
  ///
  /// Generated when the setting is turned on and shown in settings; passed to
  /// the bridge with `--token` and to the MCP endpoint as a bearer token. Never
  /// returned by the `app.settings` command or written to logs.
  final String controlServerToken;

  /// The user-configured, OpenAI-compatible inference provider that backs the
  /// voice assistant. Unconfigured by default (see
  /// [AiProviderConfig.isConfigured]).
  final AiProviderConfig aiProvider;

  bool get imperial => unit == DistanceUnit.imperial;

  /// Whether trip recording is on (a keep-limit above zero). At `0` new trips
  /// are not stored and the trips page offers to turn recording back on.
  bool get tripRecordingEnabled => recentTripsLimit > 0;

  AppSettings copyWith({
    DistanceUnit? unit,
    AppThemeMode? theme,
    AppLanguage? language,
    bool? showOsmTags,
    SearchBackend? searchBackend,
    List<String>? pinnedCategoryIds,
    PushTransport? pushTransport,
    int? recentTripsLimit,
    bool? controlServerEnabled,
    String? controlServerToken,
    AiProviderConfig? aiProvider,
  }) => AppSettings(
    unit: unit ?? this.unit,
    theme: theme ?? this.theme,
    language: language ?? this.language,
    showOsmTags: showOsmTags ?? this.showOsmTags,
    searchBackend: searchBackend ?? this.searchBackend,
    pinnedCategoryIds: pinnedCategoryIds ?? this.pinnedCategoryIds,
    pushTransport: pushTransport ?? this.pushTransport,
    recentTripsLimit: recentTripsLimit ?? this.recentTripsLimit,
    controlServerEnabled: controlServerEnabled ?? this.controlServerEnabled,
    controlServerToken: controlServerToken ?? this.controlServerToken,
    aiProvider: aiProvider ?? this.aiProvider,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.unit == unit &&
      other.theme == theme &&
      other.language == language &&
      other.showOsmTags == showOsmTags &&
      other.searchBackend == searchBackend &&
      other.pushTransport == pushTransport &&
      other.recentTripsLimit == recentTripsLimit &&
      other.controlServerEnabled == controlServerEnabled &&
      other.controlServerToken == controlServerToken &&
      other.aiProvider == aiProvider &&
      _sameList(other.pinnedCategoryIds, pinnedCategoryIds);

  @override
  int get hashCode => Object.hash(
    unit,
    theme,
    language,
    showOsmTags,
    searchBackend,
    pushTransport,
    recentTripsLimit,
    controlServerEnabled,
    controlServerToken,
    aiProvider,
    Object.hashAll(pinnedCategoryIds),
  );
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
