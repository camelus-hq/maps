import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/format.dart';
import '../../../domain/entities/speech_model.dart';
import '../../../l10n/l10n.dart';
import '../../../state/ports.dart';
import '../../../state/speech_model.dart';
import '../../common/error_text.dart';
import '../../design/play.dart';

/// The offline voice-model setup surface: the preflight checks, the download
/// progress and the one action that helps.
///
/// Shared by the Settings row and the assistant plane (both open it with
/// `showPlaySheet`), so the setup looks and behaves the same wherever the user
/// runs into it.
class SpeechModelSheet extends ConsumerStatefulWidget {
  const SpeechModelSheet({super.key});

  @override
  ConsumerState<SpeechModelSheet> createState() => _SpeechModelSheetState();
}

class _SpeechModelSheetState extends ConsumerState<SpeechModelSheet> {
  @override
  void initState() {
    super.initState();
    // The preflight touches the disk and the network, so it runs when the sheet
    // opens (and again via Retry), never on the map's first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(speechSetupProvider.notifier).refresh());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SpeechSetupState setup = ref.watch(speechSetupProvider);
    final SpeechModelInfo info = ref.watch(speechModelStoreProvider).info;
    final PlayColors colors = PlayColors.of(context);
    final SpeechPreflight checks = setup.checks;
    final bool runtimeMissing =
        checks.stateOf(SpeechCheckKind.runtime) != SpeechCheckState.pass;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        PlaySpace.lg,
        0,
        PlaySpace.lg,
        PlaySpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            context.l10n.speechModelTitle,
            style: PlayType.headline.copyWith(color: colors.ink),
          ),
          const SizedBox(height: PlaySpace.xs),
          Text(
            <String>[
              info.name,
              if (info.approximateSizeLabel.isNotEmpty)
                info.approximateSizeLabel,
            ].join(' · '),
            style: PlayType.caption.copyWith(color: colors.inkMuted),
          ),
          Text(
            context.l10n.speechModelCredit,
            style: PlayType.caption.copyWith(color: colors.inkFaint),
          ),
          const SizedBox(height: PlaySpace.md),
          Text(
            context.l10n.speechModelIntro,
            style: PlayType.body.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: PlaySpace.lg),
          _Status(setup: setup, info: info),
          const SizedBox(height: PlaySpace.md),
          for (final SpeechCheck check in checks.checks)
            _CheckRow(check: check, preflight: checks),
          if (runtimeMissing) ...<Widget>[
            const SizedBox(height: PlaySpace.md),
            _Note(text: context.l10n.speechRuntimeMissingNote),
          ],
          const SizedBox(height: PlaySpace.lg),
          _Actions(setup: setup, checks: checks),
        ],
      ),
    );
  }
}

/// The headline status: progress while downloading, the installed size, or what
/// a failed attempt reported.
class _Status extends StatelessWidget {
  const _Status({required this.setup, required this.info});

  final SpeechSetupState setup;
  final SpeechModelInfo info;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final AppLocalizations l10n = context.l10n;
    if (setup.isDownloading) {
      final double? fraction = setup.fraction;
      final String percent = fraction == null
          ? ''
          : ' · ${(fraction * 100).round()}%';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PlayProgress(value: fraction),
          const SizedBox(height: PlaySpace.sm),
          Text(
            setup.total > 0
                ? '${l10n.speechDownloading} · '
                      '${l10n.speechProgress(formatBytes(setup.received), formatBytes(setup.total))}'
                      '$percent'
                : l10n.speechDownloading,
            style: PlayType.caption.copyWith(color: colors.inkMuted),
          ),
        ],
      );
    }
    if (setup.stage == SpeechSetupStage.error) {
      final ({String text, IconData icon}) presentation = errorPresentation(
        setup.error,
        fallback: l10n.retry,
        l10n: l10n,
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(PlayIcons.error, size: 20, color: colors.coral),
          const SizedBox(width: PlaySpace.sm),
          Expanded(
            child: Text(
              presentation.text,
              style: PlayType.body.copyWith(color: colors.ink),
            ),
          ),
        ],
      );
    }
    final bool ready = setup.installed;
    return Row(
      children: <Widget>[
        Icon(
          ready ? PlayIcons.check : PlayIcons.cloudOff,
          size: 20,
          color: ready ? colors.primary : colors.inkMuted,
        ),
        const SizedBox(width: PlaySpace.sm),
        Expanded(
          child: Text(
            ready
                ? '${l10n.speechModelInstalled} · ${formatBytes(setup.received)}'
                : <String>[
                    l10n.speechModelNotInstalled,
                    if (setup.received > 0)
                      // A partial file: say how much is already on disk.
                      l10n.speechProgress(
                        formatBytes(setup.received),
                        formatBytes(setup.total),
                      ),
                  ].join(' · '),
            style: PlayType.body.copyWith(
              color: ready ? colors.ink : colors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// One preflight check: its state glyph, what it covers, and any figure.
class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.check, required this.preflight});

  final SpeechCheck check;
  final SpeechPreflight preflight;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final (IconData icon, Color color) = switch (check.state) {
      SpeechCheckState.pass => (PlayIcons.check, colors.primary),
      SpeechCheckState.warn => (PlayIcons.info, colors.inkMuted),
      SpeechCheckState.fail => (PlayIcons.error, colors.coral),
      SpeechCheckState.unknown => (PlayIcons.help, colors.inkFaint),
    };
    return PlayRow(
      leading: Icon(icon, size: 20, color: color),
      label: _label(context, check.kind),
      subtitle: _detail(context, check),
      showChevron: false,
      trailing: Text(
        _state(context, check),
        style: PlayType.caption.copyWith(color: color),
      ),
    );
  }

  static String _label(BuildContext context, SpeechCheckKind kind) =>
      switch (kind) {
        SpeechCheckKind.runtime => context.l10n.speechKindRuntime,
        SpeechCheckKind.microphone => context.l10n.speechKindMicrophone,
        SpeechCheckKind.storage => context.l10n.speechKindStorage,
        SpeechCheckKind.network => context.l10n.speechKindNetwork,
        SpeechCheckKind.model => context.l10n.speechKindModel,
      };

  static String _state(BuildContext context, SpeechCheck check) {
    // A refused microphone is not the same as a missing engine or model, so it
    // says what it needs instead of "Unavailable".
    if (check.kind == SpeechCheckKind.microphone &&
        check.state == SpeechCheckState.warn) {
      return context.l10n.speechMicrophoneDenied;
    }
    return switch (check.state) {
      SpeechCheckState.pass => context.l10n.speechStatePass,
      SpeechCheckState.warn => context.l10n.speechStateWarn,
      SpeechCheckState.fail => context.l10n.speechStateFail,
      SpeechCheckState.unknown => context.l10n.speechStateUnknown,
    };
  }

  String _detail(BuildContext context, SpeechCheck check) {
    switch (check.kind) {
      case SpeechCheckKind.storage:
        final int? free = preflight.freeBytes;
        if (free == null) {
          return context.l10n.speechStorageNeeded(
            formatBytes(preflight.requiredBytes),
          );
        }
        return <String>[
          context.l10n.speechStorageFree(formatBytes(free)),
          context.l10n.speechStorageNeeded(
            formatBytes(preflight.requiredBytes),
          ),
        ].join(' · ');
      case SpeechCheckKind.runtime:
      case SpeechCheckKind.microphone:
      case SpeechCheckKind.network:
      case SpeechCheckKind.model:
        return '';
    }
  }
}

/// A quiet explanatory line (the runtime-missing note).
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(PlayIcons.alpha, size: 18, color: colors.inkMuted),
        const SizedBox(width: PlaySpace.sm),
        Expanded(
          child: Text(
            text,
            style: PlayType.caption.copyWith(color: colors.inkMuted),
          ),
        ),
      ],
    );
  }
}

/// The single action the current state calls for.
class _Actions extends ConsumerWidget {
  const _Actions({required this.setup, required this.checks});

  final SpeechSetupState setup;
  final SpeechPreflight checks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SpeechSetupController controller = ref.read(
      speechSetupProvider.notifier,
    );
    if (setup.isDownloading) {
      return PlayButton(
        label: context.l10n.speechCancel,
        icon: PlayIcons.close,
        variant: PlayButtonVariant.ghost,
        expand: true,
        onPressed: () => unawaited(controller.cancel()),
      );
    }
    if (setup.installed) {
      return PlayButton(
        label: context.l10n.speechRemove,
        icon: PlayIcons.close,
        variant: PlayButtonVariant.ghost,
        expand: true,
        onPressed: () => unawaited(controller.remove()),
      );
    }
    final bool resume = setup.received > 0;
    return PlayButton(
      label: resume ? context.l10n.speechResume : context.l10n.speechDownload,
      icon: PlayIcons.download,
      expand: true,
      onPressed: checks.canDownload
          ? () => unawaited(controller.download())
          : null,
    );
  }
}
