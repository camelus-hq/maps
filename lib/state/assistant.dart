import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../domain/entities/ai_provider.dart';
import '../domain/entities/assistant_message.dart';
import '../domain/ports/assistant_service.dart';
import '../domain/ports/speech_to_text.dart';
import 'ports.dart';
import 'settings.dart';

/// The explicit lifecycle of the voice assistant, one phase at a time.
///
/// The overlay's edge glow, the transcript slot and the mic affordance all read
/// this single value, so they can never disagree about what the assistant is
/// doing (the same "one phase, no drifting flags" rule the search state uses).
enum AssistantPhase {
  /// Nothing is happening; the overlay is not shown.
  closed,

  /// The mic is hot: the user is speaking (or about to).
  listening,

  /// The model is working — waiting for the provider or running a tool call.
  thinking,

  /// The assistant is speaking / streaming its reply.
  speaking,

  /// The last turn failed; [AssistantState.error] carries the reason.
  error,
}

/// Immutable assistant state surfaced to the overlay.
class AssistantState {
  const AssistantState({
    this.phase = AssistantPhase.closed,
    this.transcript = '',
    this.reply = '',
    this.history = const <AssistantMessage>[],
    this.tool,
    this.error,
    this.providerMissing = false,
    this.voiceUnavailable = false,
  });

  final AssistantPhase phase;

  /// The user's words — the live (partial) speech transcript, or the last typed
  /// query. Shown top centre.
  final String transcript;

  /// The assistant's reply, streamed as it arrives.
  final String reply;

  /// Completed turns of the current conversation (user + assistant text only).
  final List<AssistantMessage> history;

  /// The name of the tool currently running, when [phase] is
  /// [AssistantPhase.thinking]; `null` otherwise.
  final String? tool;

  final AppException? error;

  /// True when the failure is "no inference provider configured", so the
  /// overlay can offer the settings shortcut instead of a generic error.
  final bool providerMissing;

  /// True when on-device speech input is not available on this build/device, so
  /// the overlay can say "type instead" instead of silently doing nothing.
  final bool voiceUnavailable;

  /// Whether the overlay should be on screen.
  bool get isOpen => phase != AssistantPhase.closed;

  /// Whether a turn is in flight (so the mic/controls are disabled).
  bool get isBusy => phase == AssistantPhase.thinking;

  AssistantState copyWith({
    AssistantPhase? phase,
    String? transcript,
    String? reply,
    List<AssistantMessage>? history,
    String? tool,
    bool clearTool = false,
    AppException? error,
    bool clearError = false,
    bool? providerMissing,
    bool? voiceUnavailable,
  }) => AssistantState(
    phase: phase ?? this.phase,
    transcript: transcript ?? this.transcript,
    reply: reply ?? this.reply,
    history: history ?? this.history,
    tool: clearTool ? null : (tool ?? this.tool),
    error: clearError ? null : (error ?? this.error),
    providerMissing: providerMissing ?? this.providerMissing,
    voiceUnavailable: voiceUnavailable ?? this.voiceUnavailable,
  );
}

/// Drives the voice assistant: the explicit phase machine, the speech
/// transcript, and the model ⇄ MCP tool loop.
///
/// The model is reached through the [AssistantService] port and the app's own
/// MCP tools through the [AssistantTools] port (see `lib/control/`). Every map
/// action the assistant takes is an app command dispatched by a tool — the very
/// same path a tap takes — so the assistant is exactly as drivable as an agent.
class AssistantController extends Notifier<AssistantState> {
  /// How many model ⇄ tool rounds one user turn may take before the loop stops,
  /// so a confused model can never spin forever.
  static const int maxToolRounds = 6;

  /// The most conversation turns kept in [AssistantState.history].
  static const int maxHistoryTurns = 10;

  /// The most characters kept from a tool result before it is fed back, so a
  /// huge payload cannot blow the context.
  static const int maxToolResultChars = 4000;

  StreamSubscription<AssistantEvent>? _subscription;
  StreamSubscription<SpeechTranscript>? _speech;
  Completer<AssistantTurnCompleted?>? _pending;
  bool _cancelled = false;

  /// Bumped whenever the microphone is stopped, so an in-flight availability
  /// probe from an earlier start cannot apply a stale result.
  int _voiceGeneration = 0;

  @override
  AssistantState build() {
    ref.onDispose(() {
      _cancelTurn();
      _stopVoice();
    });
    return const AssistantState();
  }

  /// Opens a session: the overlay appears and the mic goes hot. A no-op when a
  /// session is already open, so a second tap does not clear the conversation.
  void beginSession() {
    if (state.isOpen) {
      return;
    }
    _cancelTurn();
    _cancelled = false;
    state = const AssistantState(phase: AssistantPhase.listening);
    unawaited(_startVoice());
  }

  /// Closes the session and forgets the conversation (the overlay is dismissed).
  void endSession() {
    _cancelTurn();
    _stopVoice();
    _cancelled = false;
    state = const AssistantState();
  }

  /// Turns listening on without clearing the conversation (the mic button).
  void listen() {
    if (!state.isOpen || state.isBusy) {
      return;
    }
    state = state.copyWith(phase: AssistantPhase.listening, clearError: true);
    unawaited(_startVoice());
  }

  /// Stops listening. With a transcript already captured it sends the turn;
  /// otherwise it stays put (nothing to ask).
  void stopListening() {
    _stopVoice();
    if (state.phase != AssistantPhase.listening) {
      return;
    }
    final String transcript = state.transcript.trim();
    if (transcript.isEmpty) {
      return;
    }
    unawaited(ask(transcript));
  }

  /// Sets the (partial or final) speech transcript. Driven by the speech-to-text
  /// service, and by the `ai.transcript` command so an agent can simulate speech.
  void setTranscript(String text) {
    if (!state.isOpen || state.isBusy) {
      return;
    }
    state = state.copyWith(
      transcript: text,
      phase: AssistantPhase.listening,
      clearError: true,
    );
  }

  /// Starts on-device transcription for the current utterance, if it is
  /// available. Partial transcripts update [AssistantState.transcript] live; a
  /// final one sends the turn. When speech input is not available the session
  /// stays open with [AssistantState.voiceUnavailable] set, so the overlay can
  /// invite the user to type instead — it never fails the whole session.
  Future<void> _startVoice() async {
    _stopVoice();
    // A probe is async; a later stop (or a new turn) bumps the generation and
    // makes this one's *microphone* stale, so it can never open a second stream
    // or clobber the phase a newer turn owns.
    final int generation = _voiceGeneration;
    bool available;
    try {
      available = await ref.read(speechToTextProvider).isAvailable();
    } catch (_) {
      available = false;
    }
    if (!state.isOpen) {
      return;
    }
    if (!available) {
      // Device truth, independent of the current turn: record it without
      // disturbing a phase a turn already owns.
      state = state.copyWith(voiceUnavailable: true);
      return;
    }
    if (state.isBusy || generation != _voiceGeneration) {
      return;
    }
    state = state.copyWith(
      phase: AssistantPhase.listening,
      voiceUnavailable: false,
      clearError: true,
    );
    _speech = ref
        .read(speechToTextProvider)
        .transcribe()
        .listen(
          _onTranscript,
          onError: (Object error) {
            _stopVoice();
            _fail(
              error is AppException
                  ? error
                  : UnknownException('$error', cause: error),
            );
          },
          cancelOnError: true,
        );
  }

  void _onTranscript(SpeechTranscript update) {
    if (!state.isOpen || state.isBusy) {
      return;
    }
    final SpeechTranscript transcript = update.bounded();
    if (!transcript.isFinal) {
      state = state.copyWith(
        transcript: transcript.text,
        phase: AssistantPhase.listening,
        clearError: true,
      );
      return;
    }
    _stopVoice();
    state = state.copyWith(
      transcript: transcript.text,
      phase: AssistantPhase.listening,
      clearError: true,
    );
    if (transcript.text.isNotEmpty) {
      unawaited(ask(transcript.text));
    }
  }

  void _stopVoice() {
    _voiceGeneration++;
    final StreamSubscription<SpeechTranscript>? speech = _speech;
    _speech = null;
    unawaited(speech?.cancel());
  }

  /// Sends [text] to the model and runs the reply/tool loop. [text] defaults to
  /// the current transcript, so the UI and the `ai.ask` command share one path.
  Future<void> ask([String? text]) async {
    final String userText = (text ?? state.transcript).trim();
    if (userText.isEmpty) {
      return;
    }
    _cancelTurn();
    _stopVoice();
    _cancelled = false;

    final AiProviderConfig provider = ref.read(aiProviderProvider);
    if (!provider.isConfigured) {
      state = state.copyWith(
        phase: AssistantPhase.error,
        transcript: userText,
        reply: '',
        providerMissing: true,
        error: const UnsupportedException(
          'No inference provider is configured.',
        ),
      );
      return;
    }

    // The conversation sent to the model: system prompt + prior turns + this one.
    final List<AssistantMessage> conversation = <AssistantMessage>[
      AssistantMessage.system(provider.effectiveSystemPrompt),
      ...state.history,
      AssistantMessage.user(userText),
    ];
    state = state.copyWith(
      phase: AssistantPhase.thinking,
      transcript: userText,
      reply: '',
      clearTool: true,
      clearError: true,
      providerMissing: false,
    );

    List<AssistantToolSpec> tools;
    try {
      tools = await ref.read(assistantToolsProvider).list();
    } catch (_) {
      tools = const <AssistantToolSpec>[];
    }

    try {
      for (int round = 0; round < maxToolRounds; round++) {
        final AssistantTurnCompleted? turn = await _streamTurn(
          provider,
          conversation,
          tools,
        );
        if (turn == null) {
          // Cancelled or the stream closed without a completion: stop quietly.
          return;
        }
        conversation.add(
          AssistantMessage.assistant(turn.content, toolCalls: turn.toolCalls),
        );
        if (turn.toolCalls.isEmpty) {
          _commit(userText, turn.content);
          return;
        }
        for (final AssistantToolCall call in turn.toolCalls) {
          state = state.copyWith(
            phase: AssistantPhase.thinking,
            tool: call.name,
          );
          final String result = await _runTool(call);
          if (_cancelled) {
            return;
          }
          conversation.add(AssistantMessage.tool(result, toolCallId: call.id));
        }
      }
      // Ran out of rounds: surface what we have rather than looping.
      _commit(userText, state.reply);
    } on AppException catch (error) {
      _fail(error);
    } catch (error) {
      _fail(UnknownException('The assistant failed: $error', cause: error));
    }
  }

  /// Cancels any in-flight turn and returns to listening.
  void cancel() {
    _cancelTurn();
    _stopVoice();
    if (state.isOpen) {
      state = state.copyWith(
        phase: AssistantPhase.listening,
        clearTool: true,
        clearError: true,
      );
    }
  }

  /// Streams one model turn, updating [AssistantState.reply] as text arrives.
  Future<AssistantTurnCompleted?> _streamTurn(
    AiProviderConfig provider,
    List<AssistantMessage> conversation,
    List<AssistantToolSpec> tools,
  ) {
    final Completer<AssistantTurnCompleted?> completer =
        Completer<AssistantTurnCompleted?>();
    _pending = completer;
    _subscription = ref
        .read(assistantServiceProvider)
        .stream(provider: provider, messages: conversation, tools: tools)
        .listen(
          (AssistantEvent event) {
            switch (event) {
              case AssistantTextDelta(:final String text):
                state = state.copyWith(
                  phase: AssistantPhase.speaking,
                  reply: state.reply + text,
                  clearTool: true,
                );
              case AssistantTurnCompleted():
                if (!completer.isCompleted) {
                  completer.complete(event);
                }
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            }
          },
          onDone: () {
            if (!completer.isCompleted) {
              completer.complete(null);
            }
          },
          cancelOnError: true,
        );
    return completer.future.whenComplete(() {
      if (identical(_pending, completer)) {
        _pending = null;
      }
      final StreamSubscription<AssistantEvent>? subscription = _subscription;
      _subscription = null;
      unawaited(subscription?.cancel());
    });
  }

  /// Runs one MCP tool call. A malformed argument object or a tool-level
  /// failure is returned to the model as text, never thrown.
  Future<String> _runTool(AssistantToolCall call) async {
    final Map<String, Object?> arguments = _decodeArguments(call.arguments);
    if (arguments.isEmpty && call.arguments.trim().isNotEmpty) {
      // The arguments were sent but were not a JSON object; tell the model so
      // it can correct itself instead of silently running with no parameters.
      final Object? decoded = _tryDecode(call.arguments);
      if (decoded is! Map) {
        return 'Error: "arguments" must be a JSON object.';
      }
    }
    try {
      return await ref.read(assistantToolsProvider).call(call.name, arguments);
    } on AppException catch (error) {
      return 'Error: ${error.message}';
    } catch (error) {
      return 'Error: $error';
    }
  }

  /// Decodes a tool-call argument string into a string-keyed map, dropping
  /// anything that is not a JSON object (never throws).
  Map<String, Object?> _decodeArguments(String raw) {
    final Object? decoded = _tryDecode(raw);
    if (decoded is! Map) {
      return const <String, Object?>{};
    }
    final Map<String, Object?> arguments = <String, Object?>{};
    for (final MapEntry<Object?, Object?> entry in decoded.entries) {
      final Object? key = entry.key;
      if (key is String) {
        arguments[key] = entry.value;
      }
    }
    return arguments;
  }

  Object? _tryDecode(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(trimmed);
    } on FormatException {
      return null;
    }
  }

  /// Commits a finished turn to the display history (bounded) and returns to
  /// listening for the next thing the user says.
  void _commit(String userText, String reply) {
    final List<AssistantMessage> history = <AssistantMessage>[
      ...state.history,
      AssistantMessage.user(userText),
      AssistantMessage.assistant(reply),
    ];
    final int overflow = history.length - maxHistoryTurns * 2;
    final List<AssistantMessage> bounded = overflow > 0
        ? history.sublist(overflow)
        : history;
    state = state.copyWith(
      phase: AssistantPhase.listening,
      reply: reply,
      history: List<AssistantMessage>.unmodifiable(bounded),
      clearTool: true,
      clearError: true,
      providerMissing: false,
    );
  }

  void _fail(AppException error) {
    state = state.copyWith(
      phase: AssistantPhase.error,
      error: error,
      clearTool: true,
      providerMissing: error is UnsupportedException,
    );
  }

  void _cancelTurn() {
    _cancelled = true;
    final Completer<AssistantTurnCompleted?>? pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete(null);
    }
    final StreamSubscription<AssistantEvent>? subscription = _subscription;
    _subscription = null;
    unawaited(subscription?.cancel());
  }
}

final NotifierProvider<AssistantController, AssistantState>
assistantControllerProvider =
    NotifierProvider<AssistantController, AssistantState>(
      AssistantController.new,
    );
