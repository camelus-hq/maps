import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/app_exception.dart';
import '../../domain/entities/ai_provider.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/ports/assistant_service.dart';

/// [AssistantService] for any **OpenAI-compatible** chat-completions endpoint.
///
/// The endpoint is derived entirely from the user's [AiProviderConfig] — base
/// URL, model, optional bearer key — so a hosted API, an OpenRouter-style
/// gateway, llama.cpp's `--api`, Ollama's OpenAI shim or vLLM all work without a
/// code change. It streams Server-Sent Events (`stream: true`), assembling text
/// deltas and tool calls; a provider that answers with a single JSON body
/// instead of a stream is handled too.
///
/// All transport failures are typed (`RequestTimeoutException`,
/// `OfflineException`/`NetworkException`) and every field of the response is
/// treated as hostile: null-checked, bounded and schema-drift tolerant.
class OpenAiCompatibleAssistantService implements AssistantService {
  OpenAiCompatibleAssistantService({
    required this.client,
    this.connectTimeout = const Duration(seconds: 30),
    this.inactivityTimeout = const Duration(seconds: 60),
  });

  final http.Client client;

  /// How long to wait for the response headers before giving up.
  final Duration connectTimeout;

  /// How long the stream may go silent between chunks before it is treated as
  /// stalled (a long tool-less answer can still take a while, so this is
  /// generous).
  final Duration inactivityTimeout;

  @override
  Stream<AssistantEvent> stream({
    required AiProviderConfig provider,
    required List<AssistantMessage> messages,
    required List<AssistantToolSpec> tools,
  }) async* {
    final Uri endpoint = provider.endpoint ?? (throw _unconfigured);
    if (provider.model.trim().isEmpty) {
      throw _unconfigured;
    }

    final http.StreamedResponse response;
    try {
      response = await client
          .send(_request(endpoint, provider, messages, tools))
          .timeout(connectTimeout);
    } on TimeoutException {
      throw const RequestTimeoutException('The assistant request timed out.');
    } on http.ClientException catch (error) {
      throw OfflineException(
        'Could not reach the assistant provider.',
        cause: error,
      );
    } catch (error) {
      throw NetworkException(
        'Could not reach the assistant provider.',
        cause: error,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final String body = await _readBody(response);
      throw NetworkException(_httpMessage(response.statusCode, body));
    }

    final String contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('text/event-stream')) {
      yield* _emitWholeResponse(await _readBody(response));
      return;
    }
    yield* _emitStream(response);
  }

  static const ValidationException _unconfigured = ValidationException(
    'Configure an OpenAI-compatible provider in Settings first.',
  );

  http.Request _request(
    Uri endpoint,
    AiProviderConfig provider,
    List<AssistantMessage> messages,
    List<AssistantToolSpec> tools,
  ) {
    final http.Request request = http.Request('POST', endpoint)
      ..headers['content-type'] = 'application/json'
      ..headers['accept'] = 'text/event-stream'
      ..body = jsonEncode(_payload(provider, messages, tools));
    if (provider.apiKey.isNotEmpty) {
      request.headers['authorization'] = 'Bearer ${provider.apiKey}';
    }
    return request;
  }

  Map<String, Object?> _payload(
    AiProviderConfig provider,
    List<AssistantMessage> messages,
    List<AssistantToolSpec> tools,
  ) => <String, Object?>{
    'model': provider.model,
    'messages': <Object?>[
      for (final AssistantMessage message in messages) message.toJson(),
    ],
    'stream': true,
    if (tools.isNotEmpty) ...<String, Object?>{
      'tools': <Object?>[
        for (final AssistantToolSpec tool in tools)
          <String, Object?>{
            'type': 'function',
            'function': <String, Object?>{
              'name': tool.name,
              'description': tool.description,
              'parameters': tool.inputSchema,
            },
          },
      ],
      'tool_choice': 'auto',
    },
  };

  /// Parses the SSE stream: `data:` lines carry JSON chunks, a blank line ends
  /// an event, and `[DONE]` ends the response.
  Stream<AssistantEvent> _emitStream(http.StreamedResponse response) async* {
    final _TurnBuilder builder = _TurnBuilder();
    final Stream<String> lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .timeout(inactivityTimeout);
    final List<String> data = <String>[];

    Future<List<String>> dispatch() async {
      final String payload = data.join('\n').trim();
      data.clear();
      if (payload.isEmpty || payload == '[DONE]') {
        return const <String>[];
      }
      final String? delta = builder.handleChunk(payload);
      return delta == null ? const <String>[] : <String>[delta];
    }

    try {
      await for (final String line in lines) {
        if (line.startsWith('data:')) {
          data.add(line.substring(5).trim());
          continue;
        }
        if (line.trim().isEmpty) {
          for (final String delta in await dispatch()) {
            yield AssistantTextDelta(delta);
          }
        }
      }
      // A stream that ends without its trailing blank line still counts.
      for (final String delta in await dispatch()) {
        yield AssistantTextDelta(delta);
      }
    } on TimeoutException {
      throw const RequestTimeoutException(
        'The assistant provider stopped responding.',
      );
    } on http.ClientException catch (error) {
      throw NetworkException('The assistant connection dropped.', cause: error);
    }

    yield AssistantTurnCompleted(
      content: builder.content,
      toolCalls: builder.assemble(),
    );
  }

  /// Handles a provider that ignores `stream: true` and returns one JSON body.
  Stream<AssistantEvent> _emitWholeResponse(String body) async* {
    final _TurnBuilder builder = _TurnBuilder();
    final String? delta = builder.handleChunk(body);
    if (delta != null && delta.isNotEmpty) {
      yield AssistantTextDelta(delta);
    }
    yield AssistantTurnCompleted(
      content: builder.content,
      toolCalls: builder.assemble(),
    );
  }

  Future<String> _readBody(http.StreamedResponse response) async {
    try {
      return await response.stream.bytesToString().timeout(inactivityTimeout);
    } on TimeoutException {
      throw const RequestTimeoutException(
        'The assistant provider stopped responding.',
      );
    } on http.ClientException {
      return '';
    }
  }

  /// A message for a non-2xx response, preferring the provider's own `error`
  /// text when it sent one (bounded, never echoed unbounded).
  static String _httpMessage(int status, String body) {
    String detail = '';
    try {
      final Object? decoded = jsonDecode(body);
      if (decoded is Map) {
        final Object? error = decoded['error'];
        final Object? message = error is Map
            ? error['message']
            : decoded['message'];
        if (message is String) {
          detail = message;
        }
      }
    } on FormatException {
      detail = '';
    }
    if (detail.length > 300) {
      detail = detail.substring(0, 300);
    }
    final String trimmed = detail.trim();
    return 'The assistant provider returned HTTP $status'
        '${trimmed.isEmpty ? '' : ': $trimmed'}';
  }
}

/// Assembles one assistant turn from streamed chunks (or one whole message),
/// tolerating missing, wrongly-typed and out-of-order fields.
class _TurnBuilder {
  final StringBuffer _content = StringBuffer();
  final Map<int, _PartialCall> _calls = <int, _PartialCall>{};
  int _nextIndex = 0;

  String get content => _content.toString();

  /// Consumes one JSON payload (a stream chunk or a whole completion) and
  /// returns the newly appended content text, if any.
  String? handleChunk(String payload) {
    Object? decoded;
    try {
      decoded = jsonDecode(payload);
    } on FormatException {
      return null;
    }
    return _handleDecoded(decoded);
  }

  String? _handleDecoded(Object? decoded) {
    if (decoded is! Map) {
      return null;
    }
    final Object? choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      return null;
    }
    final Object? first = choices.first;
    if (first is! Map) {
      return null;
    }
    // Streaming chunks carry `delta`; a whole completion carries `message`.
    final Object? delta = first['delta'] ?? first['message'];
    if (delta is! Map) {
      return null;
    }
    return _consumeDelta(delta);
  }

  String? _consumeDelta(Map<Object?, Object?> delta) {
    String? text;
    final Object? content = delta['content'];
    if (content is String && content.isNotEmpty) {
      _content.write(content);
      text = content;
    }
    final Object? toolCalls = delta['tool_calls'];
    if (toolCalls is List) {
      for (final Object? entry in toolCalls) {
        if (entry is! Map) {
          continue;
        }
        _consumeToolCall(entry);
      }
    }
    return text;
  }

  void _consumeToolCall(Map<Object?, Object?> entry) {
    final Object? rawIndex = entry['index'];
    final int index = rawIndex is num
        ? rawIndex.toInt()
        : _nextIndex; // a whole completion has no `index`
    _nextIndex = index + 1;
    final _PartialCall call = _calls.putIfAbsent(index, _PartialCall.new);
    final Object? id = entry['id'];
    if (id is String && id.isNotEmpty) {
      call.id = id;
    }
    final Object? function = entry['function'];
    if (function is! Map) {
      return;
    }
    final Object? name = function['name'];
    if (name is String && name.isNotEmpty) {
      call.name = name;
    }
    final Object? arguments = function['arguments'];
    if (arguments is String) {
      call.arguments.write(arguments);
    }
  }

  /// The assembled tool calls, in index order, dropping an incomplete one (a
  /// call with no name cannot be dispatched).
  List<AssistantToolCall> assemble() {
    final List<int> indexes = _calls.keys.toList()..sort();
    final List<AssistantToolCall> calls = <AssistantToolCall>[];
    for (final int index in indexes) {
      final _PartialCall call = _calls[index]!;
      if (call.name.isEmpty) {
        continue;
      }
      calls.add(
        AssistantToolCall(
          id: call.id.isEmpty ? 'call_$index' : call.id,
          name: call.name,
          // A provider may stream arguments in fragments; an empty string is a
          // call with no parameters, not an error.
          arguments: call.arguments.isEmpty ? '{}' : call.arguments.toString(),
        ),
      );
    }
    return calls;
  }
}

/// One tool call being streamed (its `arguments` arrive in fragments).
class _PartialCall {
  String id = '';
  String name = '';
  final StringBuffer arguments = StringBuffer();
}
