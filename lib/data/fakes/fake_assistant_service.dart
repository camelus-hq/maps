import 'dart:async';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/ai_provider.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/ports/assistant_service.dart';

/// An in-memory [AssistantService] so tests (and a keyless run) exercise the
/// assistant without a network or a provider.
///
/// By default it echoes the last user message. Tests can hand it a scripted
/// queue of turns (e.g. a tool call followed by a final answer) or a failure.
class FakeAssistantService implements AssistantService {
  FakeAssistantService({
    List<AssistantTurnCompleted>? turns,
    this.failure,
    this.delay = Duration.zero,
  }) : _turns = <AssistantTurnCompleted>[...?turns];

  final List<AssistantTurnCompleted> _turns;

  /// When set, every call throws it (to exercise the error state).
  final AppException? failure;

  /// A delay before each stream resolves, to observe the thinking phase.
  final Duration delay;

  /// How many times [stream] was called (one per model round).
  int calls = 0;

  /// Holds the conversation each call was given, for assertions.
  final List<List<AssistantMessage>> seenConversations =
      <List<AssistantMessage>>[];

  /// Completes a stream only once this is completed, to hold a turn in flight
  /// and exercise cancellation. `null` streams immediately.
  Completer<void>? gate;

  @override
  Stream<AssistantEvent> stream({
    required AiProviderConfig provider,
    required List<AssistantMessage> messages,
    required List<AssistantToolSpec> tools,
  }) async* {
    calls++;
    seenConversations.add(List<AssistantMessage>.unmodifiable(messages));
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final Completer<void>? held = gate;
    if (held != null) {
      await held.future;
    }
    final AppException? error = failure;
    if (error != null) {
      throw error;
    }
    final AssistantTurnCompleted turn = _turns.isNotEmpty
        ? _turns.removeAt(0)
        : AssistantTurnCompleted(content: 'Echo: ${_lastUser(messages)}');
    if (turn.content.isNotEmpty) {
      yield AssistantTextDelta(turn.content);
    }
    yield turn;
  }

  static String _lastUser(List<AssistantMessage> messages) {
    for (final AssistantMessage message in messages.reversed) {
      if (message.role == AssistantRole.user) {
        return message.content;
      }
    }
    return '';
  }
}
