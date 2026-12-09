import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ndk_flutter/ndk_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/legal_links.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/app_update.dart';
import '../../../domain/entities/friend.dart';
import '../../../domain/entities/push.dart';
import '../../../l10n/l10n.dart';
import '../../../state/commands/commands_provider.dart';
import '../../../state/config.dart';
import '../../../state/ports.dart';
import '../../../state/push_notifications.dart';
import '../../../state/settings.dart';
import '../../../state/social.dart';
import '../../../state/update.dart';
import '../../design/play.dart';

/// Functional settings: account, distance units, theme, search provider,
/// developer options, app update and about — all in the play style.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final AppConfig config = ref.watch(appConfigProvider);
    final bool hasMapboxToken = config.hasMapboxToken;
    final bool hasCamelusToken = config.hasCamelusToken;
    const EdgeInsets pad = EdgeInsets.symmetric(horizontal: PlaySpace.xs);
    return PlayScaffold(
      appBar: PlayAppBar(title: context.l10n.settings),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          PlaySpace.md,
          0,
          PlaySpace.md,
          PlaySpace.xxl,
        ),
        children: <Widget>[
          _Section(context.l10n.settingsAccount),
          const _AccountTile(),
          _Section(context.l10n.settingsDistanceUnits),
          Padding(
            padding: pad,
            child: PlaySegmented<DistanceUnit>(
              selected: settings.unit,
              onChanged: (DistanceUnit unit) =>
                  unawaited(ref.read(settingsProvider.notifier).setUnit(unit)),
              segments: <PlaySegment<DistanceUnit>>[
                PlaySegment<DistanceUnit>(
                  value: DistanceUnit.metric,
                  label: context.l10n.unitMetric,
                ),
                PlaySegment<DistanceUnit>(
                  value: DistanceUnit.imperial,
                  label: context.l10n.unitImperial,
                ),
              ],
            ),
          ),
          _Section(context.l10n.settingsTheme),
          Padding(
            padding: pad,
            child: PlaySegmented<AppThemeMode>(
              selected: settings.theme,
              onChanged: (AppThemeMode mode) =>
                  unawaited(ref.read(settingsProvider.notifier).setTheme(mode)),
              segments: <PlaySegment<AppThemeMode>>[
                PlaySegment<AppThemeMode>(
                  value: AppThemeMode.system,
                  label: context.l10n.themeSystem,
                ),
                PlaySegment<AppThemeMode>(
                  value: AppThemeMode.light,
                  label: context.l10n.themeLight,
                ),
                PlaySegment<AppThemeMode>(
                  value: AppThemeMode.dark,
                  label: context.l10n.themeDark,
                ),
              ],
            ),
          ),
          _Section(context.l10n.settingsLanguageSection),
          Padding(
            padding: pad,
            child: Column(
              children: <Widget>[
                _LanguageRow(
                  value: AppLanguage.system,
                  label: context.l10n.languageSystem,
                  subtitle: context.l10n.languageSystemSubtitle,
                ),
                for (final AppLanguage language in supportedAppLanguages)
                  if (language != AppLanguage.system)
                    _LanguageRow(
                      value: language,
                      label: _languageLabel(context.l10n, language),
                    ),
              ],
            ),
          ),
          _Section(context.l10n.settingsSearchProvider),
          Padding(
            padding: pad,
            child: Column(
              children: <Widget>[
                _BackendRow(
                  value: SearchBackend.mapbox,
                  label: 'Mapbox',
                  subtitle: hasMapboxToken
                      ? context.l10n.settingsMapboxSubtitle
                      : context.l10n.settingsMapboxNoToken,
                ),
                _BackendRow(
                  value: SearchBackend.openstreetmap,
                  label: 'OpenStreetMap',
                  subtitle: context.l10n.settingsOsmSubtitle,
                ),
                _BackendRow(
                  value: SearchBackend.camelus,
                  label: 'Camelus',
                  subtitle: hasCamelusToken
                      ? context.l10n.settingsCamelusSubtitle
                      : context.l10n.settingsCamelusNoKey,
                ),
              ],
            ),
          ),
          _Section(context.l10n.settingsNotifications),
          Padding(
            padding: pad,
            child: PlaySegmented<PushTransport>(
              selected: settings.pushTransport,
              onChanged: (PushTransport transport) => unawaited(
                ref.read(settingsProvider.notifier).setPushTransport(transport),
              ),
              segments: <PlaySegment<PushTransport>>[
                const PlaySegment<PushTransport>(
                  value: PushTransport.firebase,
                  label: 'Firebase',
                ),
                PlaySegment<PushTransport>(
                  value: PushTransport.off,
                  label: context.l10n.off,
                ),
              ],
            ),
          ),
          Padding(
            padding: pad,
            child: PlayRow(
              icon: PlayIcons.notifications,
              label: context.l10n.settingsPushStatus,
              subtitle: _pushStatusText(
                context.l10n,
                ref.watch(pushStatusProvider),
              ),
              subtitleMaxLines: 3,
              // Tapping re-runs the registration sync, so a transient failure
              // (no token yet, server unreachable) can be retried in place.
              onTap: () =>
                  unawaited(ref.read(pushStatusProvider.notifier).refresh()),
              showChevron: false,
            ),
          ),
          _Section(context.l10n.recentTrips),
          PlayRow(
            icon: PlayIcons.route,
            label: context.l10n.settingsTripsToKeep,
            subtitle: settings.tripRecordingEnabled
                ? context.l10n.settingsTripsKeepSubtitle
                : context.l10n.settingsTripsRecordingOff,
            showChevron: false,
          ),
          Padding(
            padding: pad,
            child: PlaySegmented<int>(
              selected: settings.recentTripsLimit,
              onChanged: (int limit) => unawaited(
                ref.read(settingsProvider.notifier).setRecentTripsLimit(limit),
              ),
              segments: <PlaySegment<int>>[
                for (final int limit in recentTripsLimits)
                  PlaySegment<int>(
                    value: limit,
                    label: limit == 0 ? context.l10n.off : '$limit',
                  ),
              ],
            ),
          ),
          _Section(context.l10n.settingsDeveloper),
          PlayRow(
            icon: PlayIcons.code,
            label: context.l10n.settingsShowOsmTags,
            subtitle: context.l10n.settingsShowOsmTagsSubtitle,
            showChevron: false,
            onTap: () => unawaited(
              ref
                  .read(settingsProvider.notifier)
                  .setShowOsmTags(!settings.showOsmTags),
            ),
            trailing: PlaySwitch(
              value: settings.showOsmTags,
              semanticLabel: context.l10n.settingsShowOsmTags,
              onChanged: (bool value) => unawaited(
                ref.read(settingsProvider.notifier).setShowOsmTags(value),
              ),
            ),
          ),
          _Section(context.l10n.settingsAppUpdate),
          const _AppUpdateTile(),
          _Section(context.l10n.settingsData),
          PlayRow(
            icon: PlayIcons.recent,
            label: context.l10n.settingsClearRecentSearches,
            showChevron: false,
            onTap: () async {
              await ref.read(placesRepositoryProvider).clearRecentSearches();
              if (context.mounted) {
                showPlayToast(context, context.l10n.settingsRecentCleared);
              }
            },
          ),
          PlayRow(
            icon: PlayIcons.info,
            label: context.l10n.settingsAbout,
            showChevron: false,
            onTap: () => _showAbout(context, ref),
          ),
          PlayRow(
            icon: PlayIcons.cloudOff,
            label: context.l10n.settingsOffline,
            subtitle: context.l10n.settingsOfflineSubtitle,
            showChevron: false,
            enabled: false,
          ),
          _Section(context.l10n.settingsLegal),
          PlayRow(
            icon: PlayIcons.globe,
            label: context.l10n.legalTerms,
            showChevron: false,
            onTap: () => unawaited(
              ref.read(externalActionsProvider).openWebsite(LegalLinks.terms),
            ),
          ),
          PlayRow(
            icon: PlayIcons.lock,
            label: context.l10n.legalPrivacy,
            showChevron: false,
            onTap: () => unawaited(
              ref.read(externalActionsProvider).openWebsite(LegalLinks.privacy),
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context, WidgetRef ref) {
    final AppVersion version =
        ref.read(installedVersionProvider).value ?? AppVersion.unknown;
    unawaited(
      showPlaySheet<void>(
        context,
        builder: (BuildContext context) => _AboutSheet(
          version: version.isKnown ? version.versionName : '0.1.0',
        ),
      ),
    );
  }
}

/// A single search-provider choice row.
class _BackendRow extends ConsumerWidget {
  const _BackendRow({
    required this.value,
    required this.label,
    required this.subtitle,
  });

  final SearchBackend value;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SearchBackend selected = ref.watch(
      settingsProvider.select((AppSettings s) => s.searchBackend),
    );
    return PlayRow(
      leading: PlayRadio(selected: value == selected),
      label: label,
      subtitle: subtitle,
      showChevron: false,
      onTap: () => unawaited(
        ref.read(settingsProvider.notifier).setSearchBackend(value),
      ),
    );
  }
}

/// A single language choice row.
class _LanguageRow extends ConsumerWidget {
  const _LanguageRow({required this.value, required this.label, this.subtitle});

  final AppLanguage value;
  final String label;
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLanguage selected = ref.watch(
      settingsProvider.select((AppSettings s) => s.language),
    );
    return PlayRow(
      leading: PlayRadio(selected: value == selected),
      label: label,
      subtitle: subtitle,
      showChevron: false,
      onTap: () =>
          unawaited(ref.read(settingsProvider.notifier).setLanguage(value)),
    );
  }
}

/// The display name of [language] in the current locale.
String _languageLabel(AppLocalizations l10n, AppLanguage language) =>
    switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.english => l10n.languageEnglish,
      AppLanguage.german => l10n.languageGerman,
      AppLanguage.polish => l10n.languagePolish,
    };

/// The Nostr account: who is signed in (profile picture + name) and a way out.
///
/// Signing in happens on `/profile`; this row shows the current identity and
/// dispatches the same `social.logout` command as the profile screen, so the
/// behaviour is identical and drivable by agents.
class _AccountTile extends ConsumerWidget {
  const _AccountTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? pubkey = ref.watch(nostrPubkeyProvider).value;
    if (pubkey == null) {
      return PlayRow(
        icon: PlayIcons.user,
        label: context.l10n.settingsNotSignedIn,
        subtitle: context.l10n.settingsSignInSubtitle,
        onTap: () => context.push('/profile'),
      );
    }
    final Friend? profile = ref.watch(myProfileProvider).value;
    final NdkFlutter? ndkFlutter = ref.watch(ndkFlutterProvider);
    final String name = profile?.label ?? context.l10n.settingsSignedIn;
    final String npub = ndkFlutter?.formatNpub(pubkey) ?? _shortPubkey(pubkey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PlayRow(
          leading: PlayAvatar(
            label: name,
            imageUrl: profile?.pictureUrl,
            size: 40,
            tone: PlayTone.soft,
          ),
          label: name,
          subtitle: npub,
          onTap: () => context.push('/profile'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            PlaySpace.xs,
            PlaySpace.sm,
            PlaySpace.xs,
            PlaySpace.xs,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PlayButton(
              label: context.l10n.signOut,
              icon: PlayIcons.signOut,
              variant: PlayButtonVariant.ghost,
              size: PlayButtonSize.sm,
              onPressed: () => unawaited(_signOut(context, ref)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    await ref
        .read(commandRegistryProvider)
        .dispatch('social.logout', const <String, Object?>{});
    if (context.mounted) {
      showPlayToast(context, context.l10n.signedOut);
    }
  }

  static String _shortPubkey(String pubkey) =>
      pubkey.length <= 16 ? pubkey : '${pubkey.substring(0, 12)}…';
}

class _AppUpdateTile extends ConsumerWidget {
  const _AppUpdateTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UpdateState update = ref.watch(updateControllerProvider);
    final AsyncValue<AppVersion> installed = ref.watch(
      installedVersionProvider,
    );
    final AppVersion version = update.installed.isKnown
        ? update.installed
        : (installed.value ?? AppVersion.unknown);
    final String label = !version.isKnown
        ? context.l10n.unknown
        : version.versionName.isEmpty
        ? context.l10n.settingsVersionCode(version.versionCode)
        : context.l10n.settingsVersionName(
            version.versionName,
            version.versionCode,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PlayRow(
          icon: PlayIcons.device,
          label: context.l10n.installedVersion,
          subtitle: label,
          showChevron: false,
        ),
        ..._status(context, ref, update),
      ],
    );
  }

  List<Widget> _status(
    BuildContext context,
    WidgetRef ref,
    UpdateState update,
  ) {
    final AppRelease? release = update.release;
    if (update.installing) {
      return <Widget>[
        PlayRow(
          icon: PlayIcons.download,
          label: context.l10n.settingsInstallingUpdate,
          showChevron: false,
          trailing: SizedBox(
            width: 96,
            child: PlayProgress(
              value: update.progress > 0 && update.progress < 1
                  ? update.progress
                  : null,
            ),
          ),
        ),
      ];
    }
    if (update.updateAvailable && release != null) {
      final String? error = update.error;
      final List<String> changes = release.changes;
      final String summary =
          error ??
          (changes.isEmpty
              ? context.l10n.settingsInstallLatest
              : changes.length == 1
              ? changes.first
              : context.l10n.settingsChangesMore(
                  changes.first,
                  changes.length - 1,
                ));
      return <Widget>[
        PlayRow(
          icon: PlayIcons.download,
          label: context.l10n.settingsUpdateAvailable(release.versionName),
          subtitle: summary,
          showChevron: false,
          trailing: PlayButton(
            label: context.l10n.settingsUpdate,
            size: PlayButtonSize.sm,
            onPressed: () => unawaited(
              ref.read(updateControllerProvider.notifier).install(),
            ),
          ),
        ),
      ];
    }
    if (update.status == UpdateStatus.error) {
      return <Widget>[
        PlayRow(
          icon: PlayIcons.error,
          label: context.l10n.settingsUpdateCheckFailed,
          subtitle: update.error ?? context.l10n.settingsTryAgain,
          showChevron: false,
          trailing: PlayButton(
            label: context.l10n.retry,
            variant: PlayButtonVariant.ghost,
            size: PlayButtonSize.sm,
            onPressed: () =>
                unawaited(ref.read(updateControllerProvider.notifier).check()),
          ),
        ),
      ];
    }
    if (update.status == UpdateStatus.checking) {
      return <Widget>[
        PlayRow(
          icon: PlayIcons.loading,
          label: context.l10n.settingsCheckingUpdates,
          showChevron: false,
          trailing: const PlaySpinner(size: 22, strokeWidth: 2),
        ),
      ];
    }
    if (update.status == UpdateStatus.upToDate) {
      return <Widget>[
        PlayRow(
          icon: PlayIcons.check,
          label: context.l10n.settingsUpToDate,
          showChevron: false,
        ),
      ];
    }
    return <Widget>[
      PlayRow(
        icon: PlayIcons.refresh,
        label: context.l10n.settingsCheckUpdates,
        showChevron: false,
        onTap: () =>
            unawaited(ref.read(updateControllerProvider.notifier).check()),
      ),
    ];
  }
}

/// A section heading.
class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PlaySpace.xs,
        PlaySpace.xl,
        PlaySpace.xs,
        PlaySpace.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: PlayType.overline.copyWith(
          color: PlayColors.of(context).inkMuted,
        ),
      ),
    );
  }
}

/// The About sheet, shown from settings.
class _AboutSheet extends StatelessWidget {
  const _AboutSheet({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PlaySpace.lg,
        0,
        PlaySpace.lg,
        PlaySpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'OpenMaps',
            style: PlayType.headline.copyWith(color: colors.ink),
          ),
          const SizedBox(height: PlaySpace.xs),
          Text(
            context.l10n.aboutVersion(version),
            style: PlayType.caption.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: PlaySpace.lg),
          Text(
            context.l10n.aboutMapData,
            style: PlayType.body.copyWith(color: colors.ink),
          ),
          const SizedBox(height: PlaySpace.md),
          Text(
            context.l10n.aboutCamelus,
            style: PlayType.body.copyWith(color: colors.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// A short description of the current push state for the settings row.
String _pushStatusText(AppLocalizations l10n, PushStatus status) {
  if (!status.serverConfigured) {
    return l10n.settingsPushNoBackend;
  }
  if (!status.supported) {
    return l10n.settingsPushNotSupported;
  }
  if (status.transport == PushTransport.off) {
    return l10n.off;
  }
  if (status.registered) {
    return l10n.settingsPushRegisteredFirebase;
  }
  // Prefer the concrete reason the bootstrap recorded (sign out, no token,
  // server refusal), so a failure is never hidden behind a generic line.
  final String? error = status.error;
  if (error != null && error.isNotEmpty) {
    return error;
  }
  if (!status.permissionGranted) {
    return l10n.settingsPushPermissionDenied;
  }
  if (status.hasToken) {
    return l10n.settingsPushWaitingServer;
  }
  return l10n.settingsPushNotRegistered;
}
