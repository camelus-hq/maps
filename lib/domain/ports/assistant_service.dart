import '../entities/ai_provider.dart';
import '../entities/assistant_message.dart';

/// One function the model may call — an MCP tool advertised to it.
class AssistantToolSpec {
  const AssistantToolSpec({
    required this.name,
    required this.description,
    required this.inputSchema,
  });

  final String name;
  final String description;

  /// A JSON Schema object describing the tool's parameters.
  final Map<String, Object?> inputSchema;
}

/// A single event emitted while streaming one assistant turn.
sealed class AssistantEvent {
  const AssistantEvent();
}

/// A chunk of assistant text (for live display). The full text arrives again on
/// [AssistantTurnCompleted].
class AssistantTextDelta extends AssistantEvent {
  const AssistantTextDelta(this.text);

  final String text;
}

/// The turn finished: [content] is the assistant's text (possibly empty) and
/// [toolCalls] are the tools it wants run (possibly empty). A turn with no tool
/// calls is the model's final answer.
class AssistantTurnCompleted extends AssistantEvent {
  const AssistantTurnCompleted({
    required this.content,
    this.toolCalls = const <AssistantToolCall>[],
  });

  final String content;
  final List<AssistantToolCall> toolCalls;
}

/// Streams assistant turns from an OpenAI-compatible chat-completions endpoint.
///
/// Implemented in `lib/data/ai/` (`OpenAiCompatibleAssistantService`), with a
/// keyless in-memory fake for tests and a token-less run.
abstract interface class AssistantService {
  /// Streams one turn for [messages], offering [tools]. The stream ends after an
  /// [AssistantTurnCompleted]. A transport or provider failure surfaces as a
  /// thrown `AppException` on the stream, which the caller shows as an error
  /// state — it never crashes.
  Stream<AssistantEvent> stream({
    required AiProviderConfig provider,
    required List<AssistantMessage> messages,
    required List<AssistantToolSpec> tools,
  });
}
