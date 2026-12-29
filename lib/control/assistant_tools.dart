import 'dart:convert';

import '../domain/ports/assistant_service.dart';
import '../domain/ports/assistant_tools.dart';
import 'mcp/control_client.dart';
import 'mcp/mcp_server.dart';

/// [AssistantTools] backed by the app's **own MCP server**, reached in-process
/// (no socket hop).
///
/// The assistant therefore drives the app exactly like an external agent: it
/// sees the same four MCP tools (`camelusmaps_list_commands`,
/// `camelusmaps_execute`, `camelusmaps_state`, `camelusmaps_screenshot`) and a
/// tool call lands on a command dispatched through the command registry — the
/// very path a tap takes.
class McpAssistantTools implements AssistantTools {
  McpAssistantTools(this.server);

  final McpServer server;

  /// A hard cap on how many tools are advertised, so a runaway server cannot
  /// blow up the model's context.
  static const int maxTools = 64;

  /// A hard cap on the tool-result text fed back to the model.
  static const int maxResultChars = 8000;

  int _nextId = 1;

  @override
  Future<List<AssistantToolSpec>> list() async {
    final Object? result = await _request(
      'tools/list',
      const <String, Object?>{},
    );
    if (result is! Map) {
      return const <AssistantToolSpec>[];
    }
    final Object? tools = result['tools'];
    if (tools is! List) {
      return const <AssistantToolSpec>[];
    }
    final List<AssistantToolSpec> specs = <AssistantToolSpec>[];
    for (final Object? entry in tools) {
      if (specs.length >= maxTools) {
        break;
      }
      final AssistantToolSpec? spec = _spec(entry);
      if (spec != null) {
        specs.add(spec);
      }
    }
    return specs;
  }

  @override
  Future<String> call(String name, Map<String, Object?> arguments) async {
    final Object? result;
    try {
      result = await _request('tools/call', <String, Object?>{
        'name': name,
        'arguments': arguments,
      });
    } on ControlException catch (error) {
      return 'Error: ${error.message}';
    } catch (error) {
      return 'Error: $error';
    }
    if (result == null) {
      return 'Error: the tool returned no result.';
    }
    if (result is! Map) {
      return _bound(result.toString());
    }
    final bool isError = result['isError'] == true;
    final String text = _contentText(result['content']);
    if (text.isNotEmpty) {
      return text;
    }
    return isError ? 'Error: the tool failed.' : '{}';
  }

  /// Sends one JSON-RPC message to the MCP server and returns its `result`,
  /// throwing [ControlException] for an `error` object (which the caller turns
  /// into a tool-result string so the model can recover).
  Future<Object?> _request(String method, Map<String, Object?> params) async {
    final String? line = await server.handleLine(
      jsonEncode(<String, Object?>{
        'jsonrpc': '2.0',
        'id': _nextId++,
        'method': method,
        'params': params,
      }),
    );
    if (line == null) {
      return null;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(line);
    } on FormatException {
      throw ControlException('mcp_error', 'The MCP server sent invalid JSON.');
    }
    if (decoded is! Map) {
      return null;
    }
    final Object? error = decoded['error'];
    if (error is Map) {
      final Object? message = error['message'];
      throw ControlException(
        'mcp_error',
        message is String && message.isNotEmpty ? message : 'MCP error',
      );
    }
    return decoded['result'];
  }

  static AssistantToolSpec? _spec(Object? entry) {
    if (entry is! Map) {
      return null;
    }
    final Object? name = entry['name'];
    if (name is! String || name.trim().isEmpty) {
      return null;
    }
    final Object? description = entry['description'];
    final Object? schema = entry['inputSchema'];
    return AssistantToolSpec(
      name: name,
      description: description is String ? description : '',
      inputSchema: schema is Map
          ? _stringKeyed(schema)
          : const <String, Object?>{'type': 'object'},
    );
  }

  /// Joins the text parts of an MCP `content` list, bounded.
  static String _contentText(Object? content) {
    if (content is! List) {
      return '';
    }
    final StringBuffer buffer = StringBuffer();
    for (final Object? part in content) {
      if (buffer.length >= maxResultChars) {
        break;
      }
      if (part is! Map) {
        continue;
      }
      final Object? type = part['type'];
      final Object? text = part['text'];
      if (type == 'text' && text is String) {
        buffer.write(text);
      } else if (text is String) {
        buffer.write(text);
      }
    }
    return _bound(buffer.toString());
  }

  static String _bound(String value) => value.length <= maxResultChars
      ? value
      : '${value.substring(0, maxResultChars)}…';

  static Map<String, Object?> _stringKeyed(Map<Object?, Object?> source) {
    final Map<String, Object?> result = <String, Object?>{};
    for (final MapEntry<Object?, Object?> entry in source.entries) {
      final Object? key = entry.key;
      if (key is String) {
        result[key] = entry.value;
      }
    }
    return result;
  }
}
