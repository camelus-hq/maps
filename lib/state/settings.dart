import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/control_token.dart';
import '../domain/entities/ai_provider.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/place_category.dart';
import '../domain/entities/push.dart';
import 'ports.dart';

/// The user's app settings (units, theme), loaded from and persisted through
/// the [SettingsRepository] port.
class SettingsController extends Notifier<AppSettings> {
  bool _modified = false;

  @override
  AppSettings build() {
    unawaited(_load());
    return const AppSettings();
  }

  Future<void> _load() async {
    AppSettings loaded = await ref.read(settingsRepositoryProvider).load();
    // An install that enabled the server before tokens existed gets one lazily,
    // so the release-build server is never exposed without a token.
    if (loaded.controlServerEnabled && loaded.controlServerToken.isEmpty) {
      loaded = loaded.copyWith(controlServerToken: generateControlToken());
      await ref.read(settingsRepositoryProvider).save(loaded);
    }
    // A change made before the initial load resolved wins (never clobber it).
    if (!_modified) {
      state = loaded;
    }
  }

  Future<void> setUnit(DistanceUnit unit) async {
    if (state.unit == unit) {
      return;
    }
    _modified = true;
    state = state.copyWith(unit: unit);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  Future<void> setTheme(AppThemeMode theme) async {
    if (state.theme == theme) {
      return;
    }
    _modified = true;
    state = state.copyWith(theme: theme);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  /// Sets the interface language (see [AppLanguage]). Takes effect immediately:
  /// the app rebuilds with the new locale and the map/routing/search adapters
  /// are rebuilt so their content follows.
  Future<void> setLanguage(AppLanguage language) async {
    if (state.language == language) {
      return;
    }
    _modified = true;
    state = state.copyWith(language: language);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  Future<void> setShowOsmTags(bool show) async {
    if (state.showOsmTags == show) {
      return;
    }
    _modified = true;
    state = state.copyWith(showOsmTags: show);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  Future<void> setSearchBackend(SearchBackend backend) async {
    if (state.searchBackend == backend) {
      return;
    }
    _modified = true;
    state = state.copyWith(searchBackend: backend);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  Future<void> setPushTransport(PushTransport transport) async {
    if (state.pushTransport == transport) {
      return;
    }
    _modified = true;
    state = state.copyWith(pushTransport: transport);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  /// Sets how many recorded trips to keep (one of [recentTripsLimits]). `0`
  /// turns recording off; existing trips are kept. Anything else is ignored, so
  /// a bad caller cannot store an out-of-range value. Existing trips beyond the
  /// new limit are trimmed lazily on the next recording.
  Future<void> setRecentTripsLimit(int limit) async {
    final int sanitized = sanitizeRecentTripsLimit(limit);
    if (state.recentTripsLimit == sanitized) {
      return;
    }
    _modified = true;
    state = state.copyWith(recentTripsLimit: sanitized);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  /// Turns recorded-trip capture back on after it was set to `0`, restoring the
  /// default keep-limit ([defaultRecentTripsLimit]). A no-op when recording is
  /// already on, so tapping the trips page's button twice is harmless.
  Future<void> enableTripRecording() async {
    if (state.tripRecordingEnabled) {
      return;
    }
    await setRecentTripsLimit(defaultRecentTripsLimit);
  }

  /// Enables or disables the localhost control channel / MCP server. Applied by
  /// the bootstrap listener (`lib/main.dart`), which starts or stops the servers
  /// as this changes; the app stays lightweight while it is off.
  ///
  /// Enabling generates the shared token once (kept across restarts), so the
  /// release-build server can require it.
  Future<void> setControlServerEnabled(bool enabled) async {
    if (state.controlServerEnabled == enabled) {
      return;
    }
    _modified = true;
    final String token = enabled && state.controlServerToken.isEmpty
        ? generateControlToken()
        : state.controlServerToken;
    state = state.copyWith(
      controlServerEnabled: enabled,
      controlServerToken: token,
    );
    await ref.read(settingsRepositoryProvider).save(state);
  }

  /// Stores the user's OpenAI-compatible inference provider (the voice
  /// assistant's backend). The value is normalised first so what is persisted is
  /// what goes on the wire; the API key is stored locally only and never
  /// reported by a command.
  Future<void> setAiProvider(AiProviderConfig provider) async {
    final AiProviderConfig next = provider.sanitized();
    if (state.aiProvider == next) {
      return;
    }
    _modified = true;
    state = state.copyWith(aiProvider: next);
    await ref.read(settingsRepositoryProvider).save(state);
  }

  /// Pins the category with [id] (idempotent). Returns `false` when the pin
  /// limit is already reached, so the caller can tell the user.
  Future<bool> pinCategory(String id) async {
    final PlaceCategory? category = placeCategoryById(id);
    if (category == null) {
      return false;
    }
    final List<String> current = state.pinnedCategoryIds;
    if (current.contains(category.id)) {
      return true;
    }
    if (current.length >= maxPinnedCategories) {
      return false;
    }
    await _setPinned(<String>[...current, category.id]);
    return true;
  }

  /// Unpins the category with [id] (idempotent).
  Future<void> unpinCategory(String id) async {
    final String key = id.trim().toLowerCase();
    final List<String> current = state.pinnedCategoryIds;
    if (!current.contains(key)) {
      return;
    }
    await _setPinned(<String>[
      for (final String value in current)
        if (value != key) value,
    ]);
  }

  /// Long-press behaviour on a picker chip: pin when unpinned, unpin when
  /// already pinned. Returns which happened (or that the limit was reached).
  Future<PinResult> togglePinnedCategory(String id) async {
    final PlaceCategory? category = placeCategoryById(id);
    if (category == null) {
      return PinResult.unchanged;
    }
    if (state.pinnedCategoryIds.contains(category.id)) {
      await unpinCategory(category.id);
      return PinResult.unpinned;
    }
    final bool pinned = await pinCategory(category.id);
    return pinned ? PinResult.pinned : PinResult.limitReached;
  }

  Future<void> _setPinned(List<String> ids) async {
    _modified = true;
    state = state.copyWith(pinnedCategoryIds: List<String>.unmodifiable(ids));
    await ref.read(settingsRepositoryProvider).save(state);
  }
}

/// The outcome of a long-press on a picker chip.
enum PinResult { pinned, unpinned, limitReached, unchanged }

final NotifierProvider<SettingsController, AppSettings> settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// The locale the app renders in, or `null` to follow the device.
///
/// `MaterialApp`'s `supportedLocales` are ordered English-first, so a device
/// language we do not support falls back to English.
final Provider<Locale?> appLocaleProvider = Provider<Locale?>((Ref ref) {
  return switch (ref.watch(settingsProvider).language) {
    AppLanguage.system => null,
    AppLanguage.english => const Locale('en'),
    AppLanguage.german => const Locale('de'),
    AppLanguage.polish => const Locale('pl'),
  };
});

/// The effective language code (`en`/`de`/`pl`) handed to the map, routing and
/// search services so their content follows the interface language.
final Provider<String> activeLanguageCodeProvider = Provider<String>((Ref ref) {
  final AppLanguage language = ref.watch(settingsProvider).language;
  return resolveAppLanguageCode(
    language,
    PlatformDispatcher.instance.locales.map((Locale l) => l.languageCode),
  );
});

/// Convenience: whether distances should be formatted in imperial units.
final Provider<bool> imperialUnitsProvider = Provider<bool>(
  (Ref ref) => ref.watch(settingsProvider).imperial,
);

/// Developer option: whether the place sheet lists every OpenStreetMap tag.
final Provider<bool> showOsmTagsProvider = Provider<bool>(
  (Ref ref) => ref.watch(settingsProvider).showOsmTags,
);

/// The selected search backend (Mapbox or OpenStreetMap); the DI layer watches
/// this to pick the concrete `SearchService`.
final Provider<SearchBackend> searchBackendProvider = Provider<SearchBackend>(
  (Ref ref) => ref.watch(settingsProvider).searchBackend,
);

/// The categories pinned to the chip row under the search bar, in order.
final Provider<List<PlaceCategory>> pinnedCategoriesProvider =
    Provider<List<PlaceCategory>>(
      (Ref ref) =>
          categoriesByIds(ref.watch(settingsProvider).pinnedCategoryIds),
    );

/// The user-configured inference provider for the voice assistant.
final Provider<AiProviderConfig> aiProviderProvider =
    Provider<AiProviderConfig>(
      (Ref ref) => ref.watch(settingsProvider).aiProvider,
    );

/// Whether the first-run onboarding has been completed (persisted).
final FutureProvider<bool> onboardingSeenProvider = FutureProvider<bool>(
  (Ref ref) => ref.watch(settingsRepositoryProvider).onboardingSeen(),
);

/// Marks the onboarding done and refreshes [onboardingSeenProvider].
final Provider<Future<void> Function(bool)> setOnboardingSeenProvider =
    Provider<Future<void> Function(bool)>(
      (Ref ref) => (bool seen) async {
        await ref.read(settingsRepositoryProvider).setOnboardingSeen(seen);
        ref.invalidate(onboardingSeenProvider);
      },
    );
