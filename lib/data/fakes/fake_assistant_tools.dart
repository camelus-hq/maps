import '../../domain/ports/assistant_service.dart';
import '../../domain/ports/assistant_tools.dart';

/// An in-memory [AssistantTools] so tests (and a keyless run) can drive the
/// assistant's tool loop without the MCP server or the command registry.
class FakeAssistantTools implements AssistantTools {
  FakeAssistantTools({
    List<AssistantToolSpec>? tools,
    this.result = '{"ok":true}',
  }) : _tools = tools ?? _defaultTools;

  static const List<AssistantToolSpec> _defaultTools = <AssistantToolSpec>[
    AssistantToolSpec(
      name: 'camelusmaps_list_commands',
      description: 'List every command the app exposes.',
      inputSchema: <String, Object?>{
        'type': 'object',
        'properties': <String, Object?>{},
        'additionalProperties': false,
      },
    ),
    AssistantToolSpec(
      name: 'camelusmaps_execute',
      description: 'Dispatch any app command by id.',
      inputSchema: <String, Object?>{
        'type': 'object',
        'properties': <String, Object?>{
          'method': <String, Object?>{'type': 'string'},
          'params': <String, Object?>{'type': 'object'},
        },
        'required': <String>['method'],
        'additionalProperties': false,
      },
    ),
  ];

  final List<AssistantToolSpec> _tools;

  /// The result every [call] returns.
  String result;

  /// The `(name, arguments)` pairs [call] was invoked with, in order.
  final List<({String name, Map<String, Object?> arguments})> calls =
      <({String name, Map<String, Object?> arguments})>[];

  @override
  Future<List<AssistantToolSpec>> list() async => _tools;

  @override
  Future<String> call(String name, Map<String, Object?> arguments) async {
    calls.add((name: name, arguments: arguments));
    return result;
  }
}
