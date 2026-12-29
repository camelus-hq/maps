import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/ai_provider.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/place_category.dart';
import '../../domain/entities/push.dart';
import '../../domain/ports/app_database.dart';
import '../../domain/ports/settings_repository.dart';
import 'database/app_database_values.dart';

/// [SettingsRepository] for real devices.
///
/// The settings that only matter once the database is up — distance unit,
/// developer options, search provider and the pinned category chips — live in
/// the [AppDatabase]. The theme, the onboarding flag and the skipped-update
/// version stay in `shared_preferences`: they are read at startup (the theme
/// before the first frame) and predate the database.
///
/// On the first run after the move off `shared_preferences`, the legacy values
/// are copied into the database once (see [_migrateLegacyPrefsOnce]).
class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository({required this.database});

  /// The local store for the settings that moved out of `shared_preferences`.
  final AppDatabase database;

  // shared_preferences keys (unchanged by the move to the database).
  static const String _themeKey = 'openmaps.theme';
  static const String _onboardedKey = 'openmaps.onboarded';
  static const String _skippedUpdateKey = 'openmaps.update.skippedVersionCode';

  // Legacy shared_preferences keys, migrated into the database once.
  static const String _legacyUnitKey = 'openmaps.unit';
  static const String _legacyShowOsmTagsKey = 'openmaps.developer.showOsmTags';
  static const String _legacySearchBackendKey = 'openmaps.search.backend';
  static const String _legacyPinnedCategoriesKey =
      'openmaps.search.pinnedCategories';

  // Database keys.
  static const String _unitKey = 'settings.unit';
  static const String _showOsmTagsKey = 'settings.showOsmTags';
  static const String _searchBackendKey = 'settings.searchBackend';
  static const String _pinnedCategoriesKey = 'settings.pinnedCategories';
  static const String _pushTransportKey = 'settings.pushTransport';
  static const String _recentTripsLimitKey = 'settings.recentTripsLimit';
  static const String _languageKey = 'settings.language';
  static const String _controlServerEnabledKey =
      'settings.controlServerEnabled';
  static const String _controlServerTokenKey = 'settings.controlServerToken';
  static const String _aiProviderKey = 'settings.aiProvider';
  static const String _migratedFromPrefsKey = 'settings.migratedFromPrefs';

  Future<SharedPreferences>? _prefs;

  Future<SharedPreferences> _instance() =>
      _prefs ??= SharedPreferences.getInstance();

  @override
  Future<AppSettings> load() async {
    await _migrateLegacyPrefsOnce();
    final SharedPreferences prefs = await _instance();
    final DistanceUnit unit = switch (await database.readString(_unitKey)) {
      'imperial' => DistanceUnit.imperial,
      _ => DistanceUnit.metric,
    };
    final AppThemeMode theme = switch (prefs.getString(_themeKey)) {
      'light' => AppThemeMode.light,
      'dark' => AppThemeMode.dark,
      _ => AppThemeMode.system,
    };
    // Unknown/absent values (a renamed or removed provider, schema drift, or a
    // first run before the setting was ever written) fall back to the app's
    // default, Camelus — which itself falls back to OpenStreetMap when no
    // Camelus key is configured (see `buildSearchService`). Every current value
    // round-trips by its own name.
    final String? backendName = await database.readString(_searchBackendKey);
    final SearchBackend searchBackend = SearchBackend.values.firstWhere(
      (SearchBackend backend) => backend.name == backendName,
      orElse: () => SearchBackend.camelus,
    );
    return AppSettings(
      unit: unit,
      theme: theme,
      language: appLanguageFromStorage(await database.readString(_languageKey)),
      showOsmTags: await database.readBool(_showOsmTagsKey) ?? false,
      searchBackend: searchBackend,
      pinnedCategoryIds: await _pinnedCategories(),
      pushTransport: PushTransport.fromStorage(
        await database.readString(_pushTransportKey),
      ),
      recentTripsLimit: sanitizeRecentTripsLimit(
        await database.readInt(_recentTripsLimitKey),
      ),
      controlServerEnabled:
          await database.readBool(_controlServerEnabledKey) ?? false,
      controlServerToken:
          await database.readString(_controlServerTokenKey) ?? '',
      aiProvider: _aiProvider(await database.readString(_aiProviderKey)),
    );
  }

  /// The stored inference provider, parsed tolerantly: a missing or corrupt
  /// value (hand-edited store, schema drift) resolves to "not configured"
  /// rather than throwing.
  AiProviderConfig _aiProvider(String? stored) {
    if (stored == null || stored.isEmpty) {
      return const AiProviderConfig();
    }
    Object? decoded;
    try {
      decoded = jsonDecode(stored);
    } on FormatException {
      return const AiProviderConfig();
    }
    return AiProviderConfig.fromJson(decoded);
  }

  /// The pinned chip row: unknown ids are dropped and the list is capped.
  /// Missing entirely → the defaults; a changed catalogue that leaves nothing
  /// resolvable → the defaults (schema-drift tolerance).
  Future<List<String>> _pinnedCategories() async {
    final List<String>? stored = await database.readStringList(
      _pinnedCategoriesKey,
    );
    if (stored == null) {
      return defaultPinnedCategoryIds;
    }
    final List<String> resolved = <String>[];
    for (final String id in stored) {
      final PlaceCategory? category = placeCategoryById(id);
      if (category != null && !resolved.contains(category.id)) {
        resolved.add(category.id);
      }
      if (resolved.length >= maxPinnedCategories) {
        break;
      }
    }
    if (resolved.isEmpty) {
      return defaultPinnedCategoryIds;
    }
    return List<String>.unmodifiable(resolved);
  }

  @override
  Future<void> save(AppSettings settings) async {
    await database.writeString(_unitKey, settings.unit.name);
    await database.writeBool(_showOsmTagsKey, settings.showOsmTags);
    await database.writeString(_searchBackendKey, settings.searchBackend.name);
    await database.writeStringList(
      _pinnedCategoriesKey,
      settings.pinnedCategoryIds,
    );
    await database.writeString(_pushTransportKey, settings.pushTransport.wire);
    await database.writeInt(
      _recentTripsLimitKey,
      sanitizeRecentTripsLimit(settings.recentTripsLimit),
    );
    await database.writeString(_languageKey, settings.language.name);
    await database.writeBool(
      _controlServerEnabledKey,
      settings.controlServerEnabled,
    );
    await database.writeString(
      _controlServerTokenKey,
      settings.controlServerToken,
    );
    await database.writeString(
      _aiProviderKey,
      jsonEncode(settings.aiProvider.toJson()),
    );
    final SharedPreferences prefs = await _instance();
    await prefs.setString(_themeKey, settings.theme.name);
  }

  @override
  Future<bool> onboardingSeen() async =>
      (await _instance()).getBool(_onboardedKey) ?? false;

  @override
  Future<void> setOnboardingSeen(bool seen) async =>
      (await _instance()).setBool(_onboardedKey, seen);

  @override
  Future<int?> skippedUpdateVersionCode() async =>
      (await _instance()).getInt(_skippedUpdateKey);

  @override
  Future<void> setSkippedUpdateVersionCode(int? versionCode) async {
    final SharedPreferences prefs = await _instance();
    if (versionCode == null) {
      await prefs.remove(_skippedUpdateKey);
    } else {
      await prefs.setInt(_skippedUpdateKey, versionCode);
    }
  }

  /// One-time copy of the pre-database settings from `shared_preferences` into
  /// the database. Only fills keys the database does not already have, so it is
  /// harmless if it runs more than once and never clobbers a newer value.
  Future<void> _migrateLegacyPrefsOnce() async {
    if (await database.readBool(_migratedFromPrefsKey) ?? false) {
      return;
    }
    final SharedPreferences prefs = await _instance();
    if (await database.readString(_unitKey) == null) {
      final String? legacy = prefs.getString(_legacyUnitKey);
      if (legacy != null) {
        await database.writeString(_unitKey, legacy);
      }
    }
    if (await database.readBool(_showOsmTagsKey) == null) {
      final bool? legacy = prefs.getBool(_legacyShowOsmTagsKey);
      if (legacy != null) {
        await database.writeBool(_showOsmTagsKey, legacy);
      }
    }
    if (await database.readString(_searchBackendKey) == null) {
      final String? legacy = prefs.getString(_legacySearchBackendKey);
      if (legacy != null) {
        await database.writeString(_searchBackendKey, legacy);
      }
    }
    if (await database.readStringList(_pinnedCategoriesKey) == null) {
      final List<String>? legacy = prefs.getStringList(
        _legacyPinnedCategoriesKey,
      );
      if (legacy != null) {
        await database.writeStringList(_pinnedCategoriesKey, legacy);
      }
    }
    await database.writeBool(_migratedFromPrefsKey, true);
  }
}

/// The interface language stored in [database], or the default when unset.
///
/// For an isolate with no settings controller: the push background handler
/// shares the database but not the widget tree, so it reads the saved choice
/// directly instead of through [LocalSettingsRepository.load].
Future<AppLanguage> readStoredLanguage(AppDatabase database) async =>
    appLanguageFromStorage(
      await database.readString(LocalSettingsRepository._languageKey),
    );
