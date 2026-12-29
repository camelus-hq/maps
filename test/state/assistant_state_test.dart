import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/fakes/fake_assistant_service.dart';
import 'package:openmaps/data/fakes/fake_assistant_tools.dart';
import 'package:openmaps/domain/entities/ai_provider.dart';
import 'package:openmaps/domain/entities/assistant_message.dart';
import 'package:openmaps/domain/ports/assistant_service.dart';
import 'package:openmaps/state/assistant.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/settings.dart';

/// The voice assistant's explicit phase machine and model ⇄ tool loop.
void main() {
  late ProviderContainer container;
  late FakeAssistantService service;
  late FakeAssistantTools tools;

  setUp(() {
    service = FakeAssistantService();
    tools = FakeAssistantTools();
    container = ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(service),
        assistantToolsProvider.overrideWithValue(tools),
      ],
    );
  });

  tearDown(() => container.dispose());

  AssistantController controller() =>
      container.read(assistantControllerProvider.notifier);
  AssistantState state() => container.read(assistantControllerProvider);

  Future<void> configureProvider() => container
      .read(settingsProvider.notifier)
      .setAiProvider(
        const AiProviderConfig(
          baseUrl: 'https://api.example.com/v1',
          model: 'test-model',
        ),
      );

  test('opens listening and closes back to nothing', () {
    expect(state().phase, AssistantPhase.closed);
    expect(state().isOpen, isFalse);

    controller().beginSession();
    expect(state().phase, AssistantPhase.listening);
    expect(state().isOpen, isTrue);
    // A second open does not clear an in-progress conversation.
    controller().setTranscript('hello');
    controller().beginSession();
    expect(state().transcript, 'hello');

    controller().endSession();
    expect(state().phase, AssistantPhase.closed);
    expect(state().transcript, isEmpty);
  });

  test('records a transcript and submits it on stop', () async {
    await configureProvider();
    controller().beginSession();
    controller().setTranscript('coffee nearby');
    controller().stopListening();
    await pumpEventQueue();

    expect(state().transcript, 'coffee nearby');
    expect(state().reply, 'Echo: coffee nearby');
    // Back to listening for the next utterance, with the turn committed.
    expect(state().phase, AssistantPhase.listening);
    expect(state().history, hasLength(2));
    expect(state().history.first.role, AssistantRole.user);
  });

  test('stopListening with an empty transcript does nothing', () {
    controller().beginSession();
    controller().stopListening();
    expect(service.calls, 0);
    expect(state().phase, AssistantPhase.listening);
  });

  test('asking without a provider is a typed, non-fatal error', () async {
    controller().beginSession();
    await controller().ask('hello');

    expect(state().phase, AssistantPhase.error);
    expect(state().providerMissing, isTrue);
    expect(state().error, isA<UnsupportedException>());
    expect(service.calls, 0);
  });

  test('a plain turn streams the reply and returns to listening', () async {
    await configureProvider();
    controller().beginSession();
    await controller().ask('hello');

    expect(state().phase, AssistantPhase.listening);
    expect(state().reply, 'Echo: hello');
    expect(state().providerMissing, isFalse);
    // The system prompt is the first message the model saw.
    expect(service.seenConversations.single.first.role, AssistantRole.system);
  });

  test(
    'tool calls are executed through the tool port, then answered',
    () async {
      await configureProvider();
      service = FakeAssistantService(
        turns: <AssistantTurnCompleted>[
          const AssistantTurnCompleted(
            content: '',
            toolCalls: <AssistantToolCall>[
              AssistantToolCall(
                id: 'call_1',
                name: 'camelusmaps_execute',
                arguments:
                    '{"method":"search.query","params":{"text":"coffee"}}',
              ),
            ],
          ),
          const AssistantTurnCompleted(content: 'Found coffee nearby.'),
        ],
      );
      container.dispose();
      container = ProviderContainer(
        overrides: <Override>[
          assistantServiceProvider.overrideWithValue(service),
          assistantToolsProvider.overrideWithValue(tools),
        ],
      );
      await configureProvider();

      controller().beginSession();
      await controller().ask('find coffee');

      expect(tools.calls, hasLength(1));
      expect(tools.calls.single.name, 'camelusmaps_execute');
      expect(tools.calls.single.arguments['method'], 'search.query');
      expect(state().reply, 'Found coffee nearby.');
      // The tool result is fed back to the model as a tool message.
      final List<AssistantMessage> second = service.seenConversations[1];
      expect(second.last.role, AssistantRole.tool);
      expect(second.last.toolCallId, 'call_1');
    },
  );

  test(
    'malformed tool arguments are reported to the model, not thrown',
    () async {
      await configureProvider();
      service = FakeAssistantService(
        turns: <AssistantTurnCompleted>[
          const AssistantTurnCompleted(
            content: '',
            toolCalls: <AssistantToolCall>[
              AssistantToolCall(
                id: 'c',
                name: 'execute',
                arguments: 'not json',
              ),
            ],
          ),
          const AssistantTurnCompleted(content: 'ok'),
        ],
      );
      container.dispose();
      container = ProviderContainer(
        overrides: <Override>[
          assistantServiceProvider.overrideWithValue(service),
          assistantToolsProvider.overrideWithValue(tools),
        ],
      );
      await configureProvider();

      controller().beginSession();
      await controller().ask('go');

      // The tool never ran; the model got an error string and could correct itself.
      expect(tools.calls, isEmpty);
      final List<AssistantMessage> second = service.seenConversations[1];
      expect(second.last.content, contains('must be a JSON object'));
      expect(state().reply, 'ok');
    },
  );

  test('a provider failure surfaces as an error state', () async {
    await configureProvider();
    service = FakeAssistantService(
      failure: const NetworkException('Provider unreachable'),
    );
    container.dispose();
    container = ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(service),
        assistantToolsProvider.overrideWithValue(tools),
      ],
    );
    await configureProvider();

    controller().beginSession();
    await controller().ask('hi');
    expect(state().phase, AssistantPhase.error);
    expect(state().providerMissing, isFalse);
    expect(state().error, isA<NetworkException>());
  });

  test('cancel aborts an in-flight turn and returns to listening', () async {
    await configureProvider();
    service.gate = Completer<void>();

    controller().beginSession();
    final Future<void> pending = controller().ask('slow');
    await pumpEventQueue();
    expect(state().phase, AssistantPhase.thinking);

    controller().cancel();
    await pending;
    expect(state().phase, AssistantPhase.listening);
  });

  test('history stays within the bounded conversation window', () async {
    await configureProvider();
    controller().beginSession();
    for (int i = 0; i < AssistantController.maxHistoryTurns + 4; i++) {
      await controller().ask('turn $i');
    }
    expect(
      state().history.length,
      lessThanOrEqualTo(AssistantController.maxHistoryTurns * 2),
    );
  });
}
