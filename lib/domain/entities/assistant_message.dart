/// The conversation types the assistant exchanges with an OpenAI-compatible
/// model. Pure data: the data adapter maps these to/from the wire format.
library;

/// Who produced an [AssistantMessage].
enum AssistantRole { system, user, assistant, tool }

/// A request from the model to run one of the app's MCP tools.
///
/// [arguments] is the raw JSON object string the model produced (kept verbatim
/// so a malformed object can be reported instead of silently coerced).
class AssistantToolCall {
  const AssistantToolCall({
    required this.id,
    required this.name,
    required this.arguments,
  });

  final String id;
  final String name;
  final String arguments;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'type': 'function',
    'function': <String, Object?>{'name': name, 'arguments': arguments},
  };

  @override
  String toString() => 'AssistantToolCall($name, $arguments)';
}

/// One turn in the conversation sent to (and received from) the model.
class AssistantMessage {
  const AssistantMessage({
    required this.role,
    required this.content,
    this.toolCalls = const <AssistantToolCall>[],
    this.toolCallId,
  });

  const AssistantMessage.system(this.content)
    : role = AssistantRole.system,
      toolCalls = const <AssistantToolCall>[],
      toolCallId = null;

  const AssistantMessage.user(this.content)
    : role = AssistantRole.user,
      toolCalls = const <AssistantToolCall>[],
      toolCallId = null;

  const AssistantMessage.assistant(this.content, {this.toolCalls = const []})
    : role = AssistantRole.assistant,
      toolCallId = null;

  /// The result of running [toolCallId] (the MCP tool output).
  const AssistantMessage.tool(this.content, {required String this.toolCallId})
    : role = AssistantRole.tool,
      toolCalls = const <AssistantToolCall>[];

  final AssistantRole role;
  final String content;
  final List<AssistantToolCall> toolCalls;

  /// Set only on a [AssistantRole.tool] message: the call it answers.
  final String? toolCallId;

  Map<String, Object?> toJson() => <String, Object?>{
    'role': role.name,
    'content': content,
    if (toolCalls.isNotEmpty)
      'tool_calls': <Object?>[
        for (final AssistantToolCall call in toolCalls) call.toJson(),
      ],
    if (toolCallId != null) 'tool_call_id': toolCallId,
  };

  @override
  String toString() =>
      'AssistantMessage(${role.name}, ${content.length} chars, '
      '${toolCalls.length} calls)';
}
