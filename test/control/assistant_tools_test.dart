import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/control/assistant_tools.dart';
import 'package:openmaps/control/mcp/mcp_server.dart';
import 'package:openmaps/control/registry_control_client.dart';
import 'package:openmaps/domain/ports/assistant_service.dart';
import 'package:openmaps/state/commands/command.dart';
import 'package:openmaps/state/commands/command_registry.dart';

/// The assistant drives the app through its **own MCP server**: the tool list is
/// the MCP tool list, and a tool call dispatches an app command.
void main() {
  late int cameraCalls;
  late McpAssistantTools tools;

  setUp(() {
    cameraCalls = 0;
    final CommandRegistry registry = CommandRegistry(<Command>[
      Command(
        id: 'map.camera.get',
        description: 'Return the current map camera.',
        handler: (CommandRequest request) async {
          cameraCalls++;
          return <String, Object?>{'lat': 52.52, 'lon': 13.405, 'zoom': 12.0};
        },
      ),
      Command(
        id: 'map.explode',
        description: 'Always fails.',
        handler: (CommandRequest request) async =>
            throw const CommandException('boom', 'the map exploded'),
      ),
    ]);
    tools = McpAssistantTools(
      McpServer(control: RegistryControlClient(registry)),
    );
  });

  test('lists the MCP tool surface', () async {
    final List<AssistantToolSpec> specs = await tools.list();
    final Set<String> names = specs
        .map((AssistantToolSpec s) => s.name)
        .toSet();
    expect(
      names,
      containsAll(<String>[
        'camelusmaps_list_commands',
        'camelusmaps_execute',
        'camelusmaps_state',
        'camelusmaps_screenshot',
      ]),
    );
    final AssistantToolSpec execute = specs.firstWhere(
      (AssistantToolSpec s) => s.name == 'camelusmaps_execute',
    );
    expect(execute.description, isNotEmpty);
    expect(execute.inputSchema['type'], 'object');
  });

  test('a tool call dispatches the app command it names', () async {
    final String result = await tools.call(
      'camelusmaps_execute',
      <String, Object?>{
        'method': 'map.camera.get',
        'params': const <String, Object?>{},
      },
    );

    expect(cameraCalls, 1);
    final Object? decoded = jsonDecode(result);
    expect(decoded, isA<Map<String, Object?>>());
    expect((decoded! as Map<String, Object?>)['zoom'], 12.0);
  });

  test(
    'a failing command comes back as a readable error, not a throw',
    () async {
      final String result = await tools.call(
        'camelusmaps_execute',
        <String, Object?>{'method': 'map.explode'},
      );
      expect(result, contains('boom'));
      expect(result, contains('the map exploded'));
    },
  );

  test('an unknown tool is reported back so the model can recover', () async {
    final String result = await tools.call(
      'camelusmaps_teleport',
      const <String, Object?>{},
    );
    expect(result, contains('Unknown tool'));
  });

  test('list_commands returns the registry through the tool', () async {
    final String result = await tools.call(
      'camelusmaps_list_commands',
      const <String, Object?>{},
    );
    final Object? decoded = jsonDecode(result);
    expect(decoded, isA<List<Object?>>());
    final List<Object?> list = decoded! as List<Object?>;
    expect(
      list.whereType<Map<String, Object?>>().map(
        (Map<String, Object?> row) => row['id'],
      ),
      contains('map.camera.get'),
    );
  });
}
