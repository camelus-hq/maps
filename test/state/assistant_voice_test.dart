import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/fakes/fake_assistant_service.dart';
import 'package:openmaps/data/fakes/fake_assistant_tools.dart';
import 'package:openmaps/data/fakes/fake_speech_to_text_service.dart';
import 'package:openmaps/domain/entities/ai_provider.dart';
import 'package:openmaps/domain/ports/speech_to_text.dart';
import 'package:openmaps/state/assistant.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/settings.dart';

/// Speech-to-text wiring: partial transcripts fill the plane live, a final one
/// sends the turn, and a build without the recogniser degrades to typing instead
/// of failing.
void main() {
  late FakeAssistantService service;
  late FakeSpeechToTextService speech;

  ProviderContainer build() {
    return ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(service),
        assistantToolsProvider.overrideWithValue(FakeAssistantTools()),
        speechToTextProvider.overrideWithValue(speech),
      ],
    );
  }

  setUp(() {
    service = FakeAssistantService();
    speech = FakeSpeechToTextService();
  });

  Future<void> configure(ProviderContainer container) => container
      .read(settingsProvider.notifier)
      .setAiProvider(
        const AiProviderConfig(
          baseUrl: 'https://api.example.com/v1',
          model: 'test-model',
        ),
      );

  test('without the recogniser the session opens but invites typing', () async {
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    container.read(assistantControllerProvider.notifier).beginSession();
    await pumpEventQueue();

    final AssistantState state = container.read(assistantControllerProvider);
    expect(state.phase, AssistantPhase.listening);
    expect(state.voiceUnavailable, isTrue);
    expect(speech.starts, 0);
  });

  test('partials fill the transcript and a final sends the turn', () async {
    speech = FakeSpeechToTextService(
      available: true,
      transcripts: const <SpeechTranscript>[
        SpeechTranscript(text: 'where is', isFinal: false),
        SpeechTranscript(text: 'where is coffee', isFinal: true),
      ],
    );
    final ProviderContainer container = build();
    addTearDown(container.dispose);
    await configure(container);

    container.read(assistantControllerProvider.notifier).beginSession();
    await pumpEventQueue();

    final AssistantState state = container.read(assistantControllerProvider);
    expect(speech.starts, 1);
    expect(state.voiceUnavailable, isFalse);
    expect(state.transcript, 'where is coffee');
    expect(state.reply, 'Echo: where is coffee');
    expect(state.phase, AssistantPhase.listening);
  });

  test('stopping listening sends whatever was captured so far', () async {
    speech = FakeSpeechToTextService(
      available: true,
      transcripts: const <SpeechTranscript>[
        SpeechTranscript(text: 'coffee nearby', isFinal: false),
      ],
    );
    final ProviderContainer container = build();
    addTearDown(container.dispose);
    await configure(container);

    final AssistantController controller = container.read(
      assistantControllerProvider.notifier,
    );
    controller.beginSession();
    await pumpEventQueue();
    expect(
      container.read(assistantControllerProvider).transcript,
      'coffee nearby',
    );

    controller.stopListening();
    await pumpEventQueue();
    expect(
      container.read(assistantControllerProvider).reply,
      'Echo: coffee nearby',
    );
  });

  test('a recogniser failure is an error state, never a crash', () async {
    speech = FakeSpeechToTextService(
      available: true,
      failure: const ValidationException(
        'Microphone permission is required for voice input.',
      ),
    );
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    container.read(assistantControllerProvider.notifier).beginSession();
    await pumpEventQueue();

    final AssistantState state = container.read(assistantControllerProvider);
    expect(state.phase, AssistantPhase.error);
    expect(state.error, isA<ValidationException>());
  });

  test('closing the session releases the microphone', () async {
    speech = FakeSpeechToTextService(
      available: true,
      transcripts: const <SpeechTranscript>[
        SpeechTranscript(text: 'hello', isFinal: false),
      ],
    );
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    final AssistantController controller = container.read(
      assistantControllerProvider.notifier,
    );
    controller.beginSession();
    await pumpEventQueue();
    controller.endSession();
    await pumpEventQueue();

    expect(
      container.read(assistantControllerProvider).phase,
      AssistantPhase.closed,
    );
  });
}
