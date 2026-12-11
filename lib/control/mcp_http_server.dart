import 'dart:convert';
import 'dart:io';

import '../core/utils/control_token.dart';
import 'mcp/mcp_server.dart';

/// Hosts the MCP [server] over HTTP so agents that speak the MCP transport
/// directly can connect without the host bridge.
///
/// It implements the **stateless subset** of MCP's Streamable HTTP transport:
/// `POST /mcp` with one JSON-RPC message (or a batch array) returns a JSON
/// response; a body that is only notifications returns `202 Accepted`. There is
/// no server-initiated SSE stream, so `GET /mcp` answers `405`.
///
/// Auth: when [requiredToken] is non-empty every request must carry
/// `Authorization: Bearer <token>`, otherwise it answers `401`.
class McpHttpServer {
  McpHttpServer({
    required this.server,
    required this.port,
    InternetAddress? address,
    this.requiredToken = '',
    this.path = '/mcp',
  }) : address = address ?? InternetAddress.loopbackIPv4;

  final McpServer server;
  final int port;

  /// The interface to bind (see `controlBindAddress`).
  final InternetAddress address;
  final String requiredToken;
  final String path;

  HttpServer? _http;

  /// The port actually bound, or `null` when not running.
  int? get boundPort => _http?.port;

  Future<void> start() async {
    final HttpServer http = await HttpServer.bind(address, port);
    _http = http;
    http.listen(_handle);
  }

  Future<void> stop() async {
    await _http?.close(force: true);
    _http = null;
  }

  Future<void> _handle(HttpRequest request) async {
    final HttpResponse response = request.response;
    try {
      if (request.uri.path != path) {
        response.statusCode = HttpStatus.notFound;
        return;
      }
      if (!_authorized(request)) {
        response.statusCode = HttpStatus.unauthorized;
        response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Bearer realm="camelusmaps"',
        );
        return;
      }
      if (request.method != 'POST') {
        // Only the stateless POST endpoint exists; no GET SSE stream.
        response.statusCode = HttpStatus.methodNotAllowed;
        response.headers.set(HttpHeaders.allowHeader, 'POST');
        return;
      }
      final String body = await utf8.decoder.bind(request).join();
      final Object? reply = await _reply(body);
      if (reply == null) {
        response.statusCode = HttpStatus.accepted;
        return;
      }
      response.headers.contentType = ContentType.json;
      response.write(jsonEncode(reply));
    } catch (_) {
      // A malformed body, a closed socket or a handler failure must never take
      // the server down.
      try {
        response.statusCode = HttpStatus.internalServerError;
      } catch (_) {}
    } finally {
      try {
        await response.close();
      } catch (_) {}
    }
  }

  bool _authorized(HttpRequest request) {
    if (requiredToken.isEmpty) {
      return true;
    }
    final String? header = request.headers.value(
      HttpHeaders.authorizationHeader,
    );
    const String prefix = 'Bearer ';
    if (header == null || !header.startsWith(prefix)) {
      return false;
    }
    return constantTimeEquals(header.substring(prefix.length), requiredToken);
  }

  /// A JSON-RPC message or a batch array → the response object, or `null` when
  /// every message was a notification.
  Future<Object?> _reply(String body) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return _invalidRequest('Parse error');
    }
    if (decoded is List) {
      final List<Object?> responses = <Object?>[];
      for (final Object? message in decoded) {
        if (message is! Map<String, Object?>) {
          continue;
        }
        final String? line = await server.handleLine(jsonEncode(message));
        if (line != null) {
          responses.add(jsonDecode(line));
        }
      }
      return responses.isEmpty ? null : responses;
    }
    if (decoded is Map<String, Object?>) {
      final String? line = await server.handleLine(jsonEncode(decoded));
      return line == null ? null : jsonDecode(line);
    }
    return _invalidRequest('Invalid Request');
  }

  Map<String, Object?> _invalidRequest(String message, {int code = -32600}) =>
      <String, Object?>{
        'jsonrpc': '2.0',
        'id': null,
        'error': <String, Object?>{'code': code, 'message': message},
      };
}
