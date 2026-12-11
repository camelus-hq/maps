import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/control/control_server.dart';
import 'package:openmaps/state/commands/commands_provider.dart';

void main() {
  test('controlBindAddress is LAN in a product build, loopback otherwise', () {
    expect(controlBindAddress(productBuild: true), InternetAddress.anyIPv4);
    expect(
      controlBindAddress(productBuild: false),
      InternetAddress.loopbackIPv4,
    );
  });

  test('a LAN-bound channel still serves over loopback', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final ControlChannel channel = ControlChannel(
      registry: container.read(commandRegistryProvider),
      port: 0,
      mcpPort: 0,
      address: InternetAddress.anyIPv4,
    );

    await channel.setEnabled(true);
    addTearDown(() => channel.setEnabled(false)); // ensure the socket closes
    final int port = channel.boundPort ?? (throw StateError('no bound port'));
    expect(channel.mcpBoundPort, isNotNull);
    expect(channel.mcpBoundPort, isNot(port));

    final Socket socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      port,
    );
    socket.writeln(
      jsonEncode(<String, Object?>{'id': 1, 'method': 'app.ready'}),
    );
    final String line = await socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first;
    expect(jsonDecode(line), <String, Object?>{'id': 1, 'result': true});
    socket.destroy();
  });

  test('stays off until enabled, serves commands, then stops', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final ControlChannel channel = ControlChannel(
      registry: container.read(commandRegistryProvider),
      port: 0,
      mcpPort: 0,
    );

    // Disabling while already off is a harmless no-op.
    await channel.setEnabled(false);
    expect(channel.isRunning, isFalse);
    expect(channel.boundPort, isNull);
    expect(channel.mcpBoundPort, isNull);

    await channel.setEnabled(true);
    expect(channel.isRunning, isTrue);
    final int port = channel.boundPort ?? (throw StateError('no bound port'));

    final Socket socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      port,
    );
    socket.writeln(
      jsonEncode(<String, Object?>{'id': 1, 'method': 'app.ready'}),
    );
    final String line = await socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first;
    expect(jsonDecode(line), <String, Object?>{'id': 1, 'result': true});
    socket.destroy();

    // Enabling again while running is a no-op (no rebind failure).
    await channel.setEnabled(true);
    expect(channel.boundPort, port);

    await channel.setEnabled(false);
    expect(channel.isRunning, isFalse);
    expect(channel.boundPort, isNull);

    // The listener is gone, so a fresh connection is refused.
    await expectLater(
      Socket.connect(InternetAddress.loopbackIPv4, port),
      throwsA(isA<SocketException>()),
    );
  });
}
