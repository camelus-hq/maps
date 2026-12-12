import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/utils/control_token.dart';
import '../state/commands/command.dart';
import '../state/commands/command_registry.dart';
import 'command_error.dart';
import 'mcp/mcp_server.dart';
import 'mcp/screenshot_source.dart';
import 'mcp_http_server.dart';
import 'registry_control_client.dart';

/// The port the control channel binds when the setting enables it (and no
/// `--control <port>` override is given).
const int defaultControlPort = 7981;

/// The port the in-app MCP-over-HTTP endpoint binds.
const int defaultMcpPort = 7982;

/// The interface the control channel binds, by build mode.
///
/// A **production** build listens on every interface ([InternetAddress.anyIPv4],
/// `0.0.0.0`) so an agents host elsewhere on the local network can connect to
/// the phone. A debug/profile build keeps the old behaviour and stays on
/// loopback — the `--control <port>` development flow is reached through
/// `adb forward`, so there is no reason to expose it.
InternetAddress controlBindAddress({required bool productBuild}) =>
    productBuild ? InternetAddress.anyIPv4 : InternetAddress.loopbackIPv4;

/// JSON-lines control channel: one JSON object per line,
/// `{"id":1,"method":"…","params":{…}}` → `{"id":1,"result":…}` or
/// `{"id":1,"error":{…}}`.
///
/// Only started while the user's "Control server" setting is on (or a
/// debug/profile `--control` run). It binds [address] (loopback in development,
/// every interface in a release build — see [controlBindAddress]) and is never
/// started while the feature is off, so the app stays lightweight. When
/// [requiredToken] is set, every request must carry a matching top-level `token`
/// field. Errors never crash the connection: hostile input yields an `error`.
class ControlServer {
  ControlServer({
    required this.registry,
    required this.port,
    InternetAddress? address,
    this.requiredToken,
  }) : address = address ?? InternetAddress.loopbackIPv4;

  final CommandRegistry registry;
  final int port;

  /// The local interface to bind (see [controlBindAddress]).
  final InternetAddress address;

  /// When non-null/non-empty, requests must carry this token (release builds).
  final String? requiredToken;

  ServerSocket? _server;
  final List<Socket> _clients = <Socket>[];

  /// The port actually bound (useful when [port] is 0 for tests).
  int? get boundPort => _server?.port;

  Future<void> start() async {
    final ServerSocket server = await ServerSocket.bind(address, port);
    _server = server;
    server.listen(_handleClient);
  }

  Future<void> stop() async {
    for (final Socket client in List<Socket>.of(_clients)) {
      client.destroy();
    }
    _clients.clear();
    await _server?.close();
    _server = null;
  }

  void _handleClient(Socket socket) {
    _clients.add(socket);
    socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          (String line) => unawaited(_handleLine(socket, line)),
          onError: (Object _) => socket.destroy(),
          onDone: () => _clients.remove(socket),
          cancelOnError: true,
        );
  }

  Future<void> _handleLine(Socket socket, String line) async {
    final String trimmed = line.trim();
    if (trimmed.isEmpty) {
      return;
    }
    Object? id;
    try {
      final Object? decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, Object?>) {
        throw const CommandException(
          'bad_request',
          'Request must be a JSON object',
        );
      }
      id = decoded['id'];
      final String? token = requiredToken;
      if (token != null && token.isNotEmpty) {
        final Object? presented = decoded['token'];
        if (presented is! String || !constantTimeEquals(presented, token)) {
          throw const CommandException(
            'unauthorized',
            'Missing or invalid token',
          );
        }
      }
      final Object? method = decoded['method'];
      if (method is! String || method.isEmpty) {
        throw const CommandException('bad_request', 'Missing "method"');
      }
      final Object? rawParams = decoded['params'];
      final Map<String, Object?> params = rawParams is Map<String, Object?>
          ? rawParams
          : const <String, Object?>{};
      final Object? result = await registry.dispatch(method, params);
      _write(socket, <String, Object?>{'id': id, 'result': result});
    } on FormatException catch (_) {
      _write(socket, <String, Object?>{
        'id': id,
        'error': <String, Object?>{
          'code': 'bad_request',
          'message': 'Request is not valid JSON',
        },
      });
    } catch (error) {
      // A command handler failed: report what actually happened. A typed
      // failure keeps its message (e.g. "Place not found: node/1"), so an agent
      // can act on it instead of guessing at a generic "Command failed".
      final CommandFailure failure = describeCommandFailure(error);
      _write(socket, <String, Object?>{
        'id': id,
        'error': <String, Object?>{
          'code': failure.code,
          'message': failure.message,
        },
      });
    }
  }

  void _write(Socket socket, Map<String, Object?> payload) {
    try {
      socket.writeln(jsonEncode(payload));
    } catch (_) {
      socket.destroy();
    }
  }
}

/// Owns the lifecycle of the control surface: the JSON-lines [ControlServer]
/// **and** the in-app MCP-over-HTTP endpoint ([McpHttpServer]). Both start only
/// while the control feature is enabled and stop when it is turned off, so the
/// app binds no socket and does no work while the feature is disabled.
///
/// [setEnabled] is idempotent: calling it repeatedly with the same value is a
/// no-op, so it can be driven directly from a settings listener.
class ControlChannel {
  ControlChannel({
    required this.registry,
    required this.port,
    this.mcpPort = defaultMcpPort,
    InternetAddress? address,
    ScreenshotSource? screenshot,
    this.mcpServerName = 'camelusmaps',
  }) : address = address ?? InternetAddress.loopbackIPv4,
       screenshot = screenshot ?? const NoScreenshotSource();

  final CommandRegistry registry;
  final int port;
  final int mcpPort;

  /// The interface to bind (see [controlBindAddress]).
  final InternetAddress address;

  /// Feeds `camelusmaps_screenshot` in the in-app MCP endpoint.
  final ScreenshotSource screenshot;

  /// The `serverInfo.name` the in-app MCP endpoint reports.
  final String mcpServerName;

  ControlServer? _server;
  McpHttpServer? _mcp;
  bool _enabled = false;

  /// Whether the line-protocol server is currently listening.
  bool get isRunning => _server != null;

  /// The port actually bound by the line protocol, or `null` when not running.
  int? get boundPort => _server?.boundPort;

  /// The port actually bound by the MCP endpoint, or `null` when not running.
  int? get mcpBoundPort => _mcp?.boundPort;

  /// Starts both servers when [enabled] and they are not already running, or
  /// stops them when disabled. [token] (when non-empty) is required by both.
  /// A bind failure propagates (the caller logs it) and leaves the channel off,
  /// so a later call can retry.
  Future<void> setEnabled(bool enabled, {String token = ''}) async {
    if (enabled == _enabled) {
      return;
    }
    if (enabled) {
      final String? required = token.isEmpty ? null : token;
      final ControlServer server = ControlServer(
        registry: registry,
        port: port,
        address: address,
        requiredToken: required,
      );
      await server.start();
      final McpHttpServer mcp = McpHttpServer(
        server: McpServer(
          control: RegistryControlClient(registry),
          screenshot: screenshot,
          serverName: mcpServerName,
        ),
        port: mcpPort,
        address: address,
        requiredToken: token,
      );
      try {
        await mcp.start();
      } catch (_) {
        await server.stop();
        rethrow;
      }
      _server = server;
      _mcp = mcp;
      _enabled = true;
    } else {
      _enabled = false;
      final ControlServer? server = _server;
      final McpHttpServer? mcp = _mcp;
      _server = null;
      _mcp = null;
      await server?.stop();
      await mcp?.stop();
    }
  }
}
