import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../state/assistant.dart';
import '../../common/error_text.dart';
import '../../design/play.dart';
import '../widgets/assistant_edge_glow.dart';
import '../widgets/speech_model_sheet.dart';

/// The full-screen voice-assistant plane.
///
/// A translucent, full-bleed plane over the map (so the map stays visible but
/// not interactive): the user's words sit centred at the top, the assistant's
/// reply streams beneath, and the screen edges pulsate in a colour and rhythm
/// that says *listening* / *thinking* / *speaking* at a glance
/// ([AssistantEdgeGlow]).
///
/// All state lives in [AssistantController] — this screen only reads it and
/// dispatches. It is opened as a go_router overlay route (`/assistant`), so
/// main.dart stays flat and the back gesture dismisses it.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final TextEditingController _text = TextEditingController();
  late final AssistantController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(assistantControllerProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.beginSession();
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _dismiss() {
    _controller.endSession();
    final GoRouter? router = GoRouter.maybeOf(context);
    if (mounted && router != null && router.canPop()) {
      router.pop();
    }
  }

  void _send() {
    final String value = _text.text.trim();
    if (value.isEmpty) {
      _controller.stopListening();
      return;
    }
    _text.clear();
    unawaited(_controller.ask(value));
  }

  void _onMicPressed() {
    switch (ref.read(assistantControllerProvider).phase) {
      case AssistantPhase.listening:
        _controller.stopListening();
      case AssistantPhase.thinking:
        break; // a turn is in flight; wait for it
      case AssistantPhase.speaking:
      case AssistantPhase.error:
      case AssistantPhase.closed:
        _controller.listen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AssistantState state = ref.watch(assistantControllerProvider);
    final PlayColors colors = PlayColors.of(context);
    return AssistantEdgeGlow(
      phase: state.phase,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // The plane. It both dims the map and, being opaque to hit tests,
          // stops map gestures from reaching the surface underneath; a tap on it
          // dismisses the assistant.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _dismiss,
            child: ColoredBox(color: colors.strong.withValues(alpha: 0.88)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PlaySpace.lg,
                vertical: PlaySpace.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: PlaySpace.xl),
                  _Transcript(
                    text: state.transcript,
                    placeholder: state.voiceUnavailable
                        ? context.l10n.assistantTypeHint
                        : context.l10n.assistantListening,
                  ),
                  const SizedBox(height: PlaySpace.lg),
                  Expanded(child: _Middle(state: state)),
                  _Composer(
                    controller: _text,
                    enabled: !state.isBusy,
                    onSubmitted: (_) => _send(),
                  ),
                  const SizedBox(height: PlaySpace.md),
                  _Controls(
                    state: state,
                    onMic: _onMicPressed,
                    onClose: _dismiss,
                  ),
                  const SizedBox(height: PlaySpace.sm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The user's words, centred at the top of the plane.
class _Transcript extends StatelessWidget {
  const _Transcript({required this.text, required this.placeholder});

  final String text;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final bool empty = text.trim().isEmpty;
    return Text(
      empty ? placeholder : text,
      textAlign: TextAlign.center,
      maxLines: 5,
      overflow: TextOverflow.ellipsis,
      style: PlayType.headline.copyWith(
        color: empty
            ? colors.onStrong.withValues(alpha: 0.55)
            : colors.onStrong,
      ),
    );
  }
}

/// The assistant's reply / status, filling the space above the composer.
class _Middle extends StatelessWidget {
  const _Middle({required this.state});

  final AssistantState state;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    if (state.phase == AssistantPhase.error) {
      return _ErrorBlock(state: state);
    }
    final bool showReply = state.reply.trim().isNotEmpty;
    return Column(
      children: <Widget>[
        const Spacer(),
        Text(
          _status(context, state),
          textAlign: TextAlign.center,
          style: PlayType.caption.copyWith(
            color: colors.onStrong.withValues(alpha: 0.7),
          ),
        ),
        if (state.voiceUnavailable && !showReply) ...<Widget>[
          const SizedBox(height: PlaySpace.md),
          PlayButton(
            label: context.l10n.assistantSetUpVoice,
            icon: PlayIcons.download,
            variant: PlayButtonVariant.soft,
            onPressed: () => unawaited(
              showPlaySheet<void>(
                context,
                heightFactor: 0.9,
                builder: (BuildContext context) => const SpeechModelSheet(),
              ),
            ),
          ),
        ],
        if (showReply) ...<Widget>[
          const SizedBox(height: PlaySpace.sm),
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                state.reply,
                textAlign: TextAlign.center,
                style: PlayType.body.copyWith(color: colors.onStrong),
              ),
            ),
          ),
        ],
        const Spacer(),
      ],
    );
  }

  static String _status(BuildContext context, AssistantState state) =>
      switch (state.phase) {
        AssistantPhase.listening =>
          state.voiceUnavailable && state.transcript.trim().isEmpty
              ? context.l10n.assistantVoiceUnavailable
              : context.l10n.assistantListening,
        AssistantPhase.thinking =>
          state.tool == null
              ? context.l10n.assistantThinking
              : context.l10n.assistantRunningTool(state.tool ?? ''),
        AssistantPhase.speaking => context.l10n.assistantSpeaking,
        AssistantPhase.error => context.l10n.assistantError,
        AssistantPhase.closed => '',
      };
}

/// The error state: a provider prompt with a settings shortcut, or the typed
/// failure with a retry.
class _ErrorBlock extends ConsumerWidget {
  const _ErrorBlock({required this.state});

  final AssistantState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayColors colors = PlayColors.of(context);
    final bool missing = state.providerMissing;
    final ({String text, IconData icon}) presentation = errorPresentation(
      state.error,
      fallback: context.l10n.assistantError,
      l10n: context.l10n,
    );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            missing ? PlayIcons.assistant : presentation.icon,
            size: 40,
            color: colors.onStrong.withValues(alpha: 0.85),
          ),
          const SizedBox(height: PlaySpace.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PlaySpace.lg),
            child: Text(
              missing
                  ? context.l10n.assistantProviderMissing
                  : presentation.text,
              textAlign: TextAlign.center,
              style: PlayType.body.copyWith(color: colors.onStrong),
            ),
          ),
          const SizedBox(height: PlaySpace.lg),
          PlayButton(
            label: missing
                ? context.l10n.assistantOpenSettings
                : context.l10n.retry,
            icon: missing ? PlayIcons.tune : PlayIcons.refresh,
            variant: PlayButtonVariant.soft,
            onPressed: missing
                ? () => context.push('/settings')
                : () => unawaited(
                    ref.read(assistantControllerProvider.notifier).ask(),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The type-instead composer, so the assistant is usable (and drivable) without
/// the microphone.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return PlayTextField(
      controller: controller,
      hint: context.l10n.assistantTypeHint,
      enabled: enabled,
      textInputAction: TextInputAction.send,
      onSubmitted: onSubmitted,
      leading: Icon(
        PlayIcons.assistant,
        size: 20,
        color: PlayColors.of(context).inkMuted,
      ),
      trailing: PlayIconButton(
        icon: PlayIcons.send,
        variant: PlayIconButtonVariant.plain,
        size: 26,
        iconSize: 18,
        semanticLabel: context.l10n.assistantSend,
        onPressed: enabled ? () => onSubmitted(controller.text) : null,
      ),
    );
  }
}

/// The close + mic controls at the foot of the plane.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.state,
    required this.onMic,
    required this.onClose,
  });

  final AssistantState state;
  final VoidCallback onMic;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    // Only offer "stop" when a microphone is actually open; without the
    // recogniser the button just (re)tries to start it.
    final bool listening =
        state.phase == AssistantPhase.listening && !state.voiceUnavailable;
    final bool busy = state.isBusy;
    return Row(
      children: <Widget>[
        PlayIconButton(
          icon: PlayIcons.close,
          variant: PlayIconButtonVariant.surface,
          size: 52,
          iconSize: 24,
          semanticLabel: context.l10n.close,
          onPressed: onClose,
        ),
        Expanded(
          child: Center(
            child: busy
                ? PlaySpinner(size: 34, color: colors.onStrong)
                : PlayIconButton(
                    icon: listening ? PlayIcons.stop : PlayIcons.microphone,
                    variant: PlayIconButtonVariant.primary,
                    size: 72,
                    iconSize: 30,
                    tone: listening ? PlayTone.coral : null,
                    semanticLabel: listening
                        ? context.l10n.assistantMicStop
                        : context.l10n.assistantMicStart,
                    onPressed: onMic,
                  ),
          ),
        ),
        const SizedBox(width: 52),
      ],
    );
  }
}
