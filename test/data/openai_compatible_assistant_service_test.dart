import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/ai/openai_compatible_assistant_service.dart';
import 'package:openmaps/domain/entities/ai_provider.dart';
import 'package:openmaps/domain/entities/assistant_message.dart';
import 'package:openmaps/domain/ports/assistant_service.dart';

/// The OpenAI-compatible chat adapter: streaming, tool-call assembly, the
/// non-streaming fallback, and typed failures — all against a fake HTTP client.
void main() {
  const AiProviderConfig provider = AiProviderConfig(
    baseUrl: 'https://api.example.com/v1',
    model: 'test-model',
    apiKey: 'secret',
  );

  const List<AssistantMessage> conversation = <AssistantMessage>[
    AssistantMessage.system('You are a map assistant.'),
    AssistantMessage.user('coffee near me'),
  ];

  const List<AssistantToolSpec> tools = <AssistantToolSpec>[
    AssistantToolSpec(
      name: 'camelusmaps_execute',
      description: 'Dispatch a command.',
      inputSchema: <String, Object?>{
        'type': 'object',
        'properties': <String, Object?>{
          'method': <String, Object?>{'type': 'string'},
        },
      },
    ),
  ];

  String sse(List<String> payloads) =>
      payloads.map((String payload) => 'data: $payload\n\n').join();

  test('streams text deltas and completes the turn', () async {
    final http.Client client = MockClient((http.Request request) async {
      return http.Response(
        sse(<String>[
          jsonEncode(<String, Object?>{
            'choices': <Object?>[
              <String, Object?>{
                'delta': <String, Object?>{'role': 'assistant'},
              },
            ],
          }),
          jsonEncode(<String, Object?>{
            'choices': <Object?>[
              <String, Object?>{
                'delta': <String, Object?>{'content': 'Two '},
              },
            ],
          }),
          jsonEncode(<String, Object?>{
            'choices': <Object?>[
              <String, Object?>{
                'delta': <String, Object?>{'content': 'cafés.'},
              },
            ],
          }),
          '[DONE]',
        ]),
        200,
        headers: const <String, String>{
          'content-type': 'text/event-stream; charset=utf-8',
        },
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    final List<AssistantEvent> events = await service
        .stream(provider: provider, messages: conversation, tools: tools)
        .toList();

    final List<String> deltas = <String>[
      for (final AssistantEvent event in events)
        if (event is AssistantTextDelta) event.text,
    ];
    expect(deltas, <String>['Two ', 'cafés.']);
    final AssistantTurnCompleted done = events.last as AssistantTurnCompleted;
    expect(done.content, 'Two cafés.');
    expect(done.toolCalls, isEmpty);
  });

  test('sends the model, messages, tools and bearer key', () async {
    late http.Request captured;
    final http.Client client = MockClient((http.Request request) async {
      captured = request;
      return http.Response(
        sse(<String>['[DONE]']),
        200,
        headers: const <String, String>{'content-type': 'text/event-stream'},
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    await service
        .stream(provider: provider, messages: conversation, tools: tools)
        .toList();

    expect(captured.method, 'POST');
    expect(
      captured.url.toString(),
      'https://api.example.com/v1/chat/completions',
    );
    expect(captured.headers['authorization'], 'Bearer secret');
    final Map<String, Object?> body =
        jsonDecode(captured.body) as Map<String, Object?>;
    expect(body['model'], 'test-model');
    expect(body['stream'], isTrue);
    expect((body['messages']! as List<Object?>).length, 2);
    final Map<String, Object?> firstTool =
        (body['tools']! as List<Object?>).first as Map<String, Object?>;
    expect(
      (firstTool['function']! as Map<String, Object?>)['name'],
      'camelusmaps_execute',
    );
    expect(body['tool_choice'], 'auto');
  });

  test('omits the Authorization header without a key', () async {
    late http.Request captured;
    final http.Client client = MockClient((http.Request request) async {
      captured = request;
      return http.Response(
        sse(<String>['[DONE]']),
        200,
        headers: const <String, String>{'content-type': 'text/event-stream'},
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    await service
        .stream(
          provider: provider.copyWith(apiKey: ''),
          messages: conversation,
          tools: const <AssistantToolSpec>[],
        )
        .toList();

    expect(captured.headers.containsKey('authorization'), isFalse);
    final Map<String, Object?> body =
        jsonDecode(captured.body) as Map<String, Object?>;
    expect(body.containsKey('tools'), isFalse);
  });

  test('assembles tool calls streamed in fragments', () async {
    final http.Client client = MockClient((http.Request request) async {
      return http.Response(
        sse(<String>[
          jsonEncode(<String, Object?>{
            'choices': <Object?>[
              <String, Object?>{
                'delta': <String, Object?>{
                  'tool_calls': <Object?>[
                    <String, Object?>{
                      'index': 0,
                      'id': 'call_1',
                      'type': 'function',
                      'function': <String, Object?>{
                        'name': 'camelusmaps_execute',
                        'arguments': '{"method":"search.',
                      },
                    },
                  ],
                },
              },
            ],
          }),
          jsonEncode(<String, Object?>{
            'choices': <Object?>[
              <String, Object?>{
                'delta': <String, Object?>{
                  'tool_calls': <Object?>[
                    <String, Object?>{
                      'index': 0,
                      'function': <String, Object?>{
                        'arguments': 'query","params":{"text":"coffee"}}',
                      },
                    },
                  ],
                },
              },
            ],
          }),
          '[DONE]',
        ]),
        200,
        headers: const <String, String>{'content-type': 'text/event-stream'},
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    final AssistantTurnCompleted done =
        (await service
                    .stream(
                      provider: provider,
                      messages: conversation,
                      tools: tools,
                    )
                    .toList())
                .last
            as AssistantTurnCompleted;

    expect(done.toolCalls, hasLength(1));
    expect(done.toolCalls.single.id, 'call_1');
    expect(done.toolCalls.single.name, 'camelusmaps_execute');
    expect(jsonDecode(done.toolCalls.single.arguments), <String, Object?>{
      'method': 'search.query',
      'params': <String, Object?>{'text': 'coffee'},
    });
  });

  test('handles a provider that returns one JSON body, not a stream', () async {
    final http.Client client = MockClient((http.Request request) async {
      return http.Response(
        jsonEncode(<String, Object?>{
          'choices': <Object?>[
            <String, Object?>{
              'message': <String, Object?>{
                'role': 'assistant',
                'content': 'Here you go.',
                'tool_calls': <Object?>[
                  <String, Object?>{
                    'id': 'call_9',
                    'type': 'function',
                    'function': <String, Object?>{
                      'name': 'camelusmaps_state',
                      'arguments': '{}',
                    },
                  },
                ],
              },
            },
          ],
        }),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    final AssistantTurnCompleted done =
        (await service
                    .stream(
                      provider: provider,
                      messages: conversation,
                      tools: tools,
                    )
                    .toList())
                .last
            as AssistantTurnCompleted;

    expect(done.content, 'Here you go.');
    expect(done.toolCalls.single.name, 'camelusmaps_state');
  });

  test('surfaces the provider error message on a non-2xx response', () async {
    final http.Client client = MockClient((http.Request request) async {
      return http.Response(
        jsonEncode(<String, Object?>{
          'error': <String, Object?>{'message': 'invalid api key'},
        }),
        401,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    await expectLater(
      service
          .stream(provider: provider, messages: conversation, tools: tools)
          .toList(),
      throwsA(
        isA<NetworkException>().having(
          (NetworkException e) => e.message,
          'message',
          allOf(contains('401'), contains('invalid api key')),
        ),
      ),
    );
  });

  test('a connection failure is an offline error', () async {
    final http.Client client = MockClient((http.Request request) async {
      throw http.ClientException('Connection refused');
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    await expectLater(
      service
          .stream(provider: provider, messages: conversation, tools: tools)
          .toList(),
      throwsA(isA<OfflineException>()),
    );
  });

  test('an unconfigured provider is a validation error', () async {
    final http.Client client = MockClient((http.Request request) async {
      fail('no request should be sent');
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    await expectLater(
      service
          .stream(
            provider: const AiProviderConfig(),
            messages: conversation,
            tools: tools,
          )
          .toList(),
      throwsA(isA<ValidationException>()),
    );
  });

  test('malformed chunks are skipped, not fatal', () async {
    final http.Client client = MockClient((http.Request request) async {
      return http.Response(
        sse(<String>[
          'not json at all',
          jsonEncode(<String, Object?>{'choices': <Object?>[]}),
          jsonEncode(<String, Object?>{
            'choices': <Object?>[
              <String, Object?>{
                'delta': <String, Object?>{'content': 'ok'},
              },
            ],
          }),
          '[DONE]',
        ]),
        200,
        headers: const <String, String>{'content-type': 'text/event-stream'},
      );
    });
    final OpenAiCompatibleAssistantService service =
        OpenAiCompatibleAssistantService(client: client);

    final AssistantTurnCompleted done =
        (await service
                    .stream(
                      provider: provider,
                      messages: conversation,
                      tools: tools,
                    )
                    .toList())
                .last
            as AssistantTurnCompleted;

    expect(done.content, 'ok');
  });
}
