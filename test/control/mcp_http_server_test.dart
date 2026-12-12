import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/control/mcp/mcp_server.dart';
import 'package:openmaps/control/mcp_http_server.dart';
import 'package:openmaps/control/registry_control_client.dart';
import 'package:openmaps/state/commands/commands_provider.dart';

void main() {
  late ProviderContainer container;
  late McpHttpServer server;
  late int port;

  setUp(() async {
    container = ProviderContainer();
    final McpServer mcp = McpServer(
      control: RegistryControlClient(container.read(commandRegistryProvider)),
      serverName: 'camelusmaps',
    );
    server = McpHttpServer(server: mcp, port: 0, requiredToken: 'sekret');
    await server.start();
    port = server.boundPort ?? (throw StateError('no bound port'));
  });

  tearDown(() async {
    await server.stop();
    container.dispose();
  });

  Future<(int, String)> post(Object body, {String? token}) async {
    final HttpClient client = HttpClient();
    final HttpClientRequest request = await client.postUrl(
      Uri.parse('http://127.0.0.1:$port/mcp'),
    );
    request.headers.contentType = ContentType.json;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    request.write(jsonEncode(body));
    final HttpClientResponse response = await request.close();
    final String text = await utf8.decoder.bind(response).join();
    client.close();
    return (response.statusCode, text);
  }

  Map<String, Object?> message(String method, [Object? id = 1]) =>
      <String, Object?>{'jsonrpc': '2.0', 'id': id, 'method': method};

  test('rejects a request without the bearer token', () async {
    final (int status, String _) = await post(message('initialize'));
    expect(status, HttpStatus.unauthorized);
  });

  test('rejects a wrong bearer token', () async {
    final (int status, String _) = await post(
      message('initialize'),
      token: 'nope',
    );
    expect(status, HttpStatus.unauthorized);
  });

  test('answers initialize with the server info', () async {
    final (int status, String body) = await post(
      message('initialize'),
      token: 'sekret',
    );
    expect(status, HttpStatus.ok);
    final Map<String, Object?> decoded =
        jsonDecode(body) as Map<String, Object?>;
    final Map<String, Object?> result =
        decoded['result'] as Map<String, Object?>;
    expect(
      (result['serverInfo'] as Map<String, Object?>)['name'],
      'camelusmaps',
    );
  });

  test('lists the four tools over HTTP', () async {
    final (int status, String body) = await post(
      message('tools/list'),
      token: 'sekret',
    );
    expect(status, HttpStatus.ok);
    final Map<String, Object?> result =
        (jsonDecode(body) as Map<String, Object?>)['result']
            as Map<String, Object?>;
    final List<Object?> tools = result['tools'] as List<Object?>;
    expect(tools, hasLength(4));
  });

  test('executes a command through the in-app registry', () async {
    final (int status, String body) = await post(<String, Object?>{
      'jsonrpc': '2.0',
      'id': 2,
      'method': 'tools/call',
      'params': <String, Object?>{
        'name': 'camelusmaps_execute',
        'arguments': <String, Object?>{'method': 'app.ready'},
      },
    }, token: 'sekret');
    expect(status, HttpStatus.ok);
    expect(body, contains('true'));
  });

  test('an execute failure names the reason through the in-app MCP', () async {
    final (int status, String body) = await post(<String, Object?>{
      'jsonrpc': '2.0',
      'id': 10,
      'method': 'tools/call',
      'params': <String, Object?>{
        'name': 'camelusmaps_execute',
        'arguments': <String, Object?>{
          'method': 'place.select',
          'params': <String, Object?>{'id': 'relation/12080467'},
        },
      },
    }, token: 'sekret');
    expect(status, HttpStatus.ok);
    final Map<String, Object?> result =
        (jsonDecode(body) as Map<String, Object?>)['result']
            as Map<String, Object?>;
    expect(result['isError'], isTrue);
    final String text =
        ((result['content'] as List<Object?>).first
                as Map<String, Object?>)['text']!
            as String;
    expect(text, contains('not_found'));
    expect(text, contains('relation/12080467'));
    expect(text, isNot(contains('Command failed')));
  });

  test('a batch returns an array of responses', () async {
    final (int status, String body) = await post(<Object?>[
      message('initialize', 1),
      message('ping', 2),
    ], token: 'sekret');
    expect(status, HttpStatus.ok);
    expect(jsonDecode(body), hasLength(2));
  });

  test('a notification-only body is accepted with 202', () async {
    final (int status, String _) = await post(<String, Object?>{
      'jsonrpc': '2.0',
      'method': 'notifications/initialized',
    }, token: 'sekret');
    expect(status, HttpStatus.accepted);
  });

  test('GET is not allowed (no SSE stream)', () async {
    final HttpClient client = HttpClient();
    final HttpClientRequest request = await client.getUrl(
      Uri.parse('http://127.0.0.1:$port/mcp'),
    );
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer sekret');
    final HttpClientResponse response = await request.close();
    await response.drain<void>();
    client.close();
    expect(response.statusCode, HttpStatus.methodNotAllowed);
  });

  test('an unknown path is a 404', () async {
    final HttpClient client = HttpClient();
    final HttpClientRequest request = await client.getUrl(
      Uri.parse('http://127.0.0.1:$port/other'),
    );
    final HttpClientResponse response = await request.close();
    await response.drain<void>();
    client.close();
    expect(response.statusCode, HttpStatus.notFound);
  });
}
