import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/ai/platform_speech_to_text_service.dart';
import 'package:openmaps/domain/ports/speech_to_text.dart';

/// The platform speech adapter: it drives the native Fluid Speech Mini binding
/// through channels and, where that binding is absent, reports itself
/// unavailable instead of crashing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel control = MethodChannel(
    PlatformSpeechToTextService.controlChannel,
  );
  const EventChannel events = EventChannel(
    PlatformSpeechToTextService.transcriptChannel,
  );

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(events, null);
  });

  test('is unavailable when no native binding answers', () async {
    final PlatformSpeechToTextService service = PlatformSpeechToTextService();
    expect(await service.isAvailable(), isFalse);
  });

  test('reports the binding availability', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, (MethodCall call) async {
          return call.method == 'isAvailable' ? true : null;
        });
    final PlatformSpeechToTextService service = PlatformSpeechToTextService();
    expect(await service.isAvailable(), isTrue);
  });

  test('transcribe throws a typed error when the binding is absent', () async {
    final PlatformSpeechToTextService service = PlatformSpeechToTextService();
    await expectLater(
      service.transcribe().toList(),
      throwsA(isA<UnsupportedException>()),
    );
  });

  test('maps a refused microphone permission to a typed error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, (MethodCall call) async {
          if (call.method == 'start') {
            throw PlatformException(
              code: 'permission',
              message: 'Microphone permission denied',
            );
          }
          return null;
        });
    final PlatformSpeechToTextService service = PlatformSpeechToTextService();
    await expectLater(
      service.transcribe().toList(),
      throwsA(
        isA<ValidationException>().having(
          (ValidationException e) => e.message,
          'message',
          contains('permission'),
        ),
      ),
    );
  });

  test('streams transcripts from the native side', () async {
    final List<MethodCall> calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, (MethodCall call) async {
          calls.add(call);
          return call.method == 'isAvailable' ? true : null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          events,
          MockStreamHandler.inline(
            onListen: (Object? arguments, MockStreamHandlerEventSink sink) {
              sink.success(<String, Object?>{
                'text': 'hello',
                'isFinal': false,
              });
              sink.success(<String, Object?>{
                'text': 'hello world',
                'isFinal': true,
              });
              sink.endOfStream();
            },
          ),
        );

    final PlatformSpeechToTextService service = PlatformSpeechToTextService();
    final List<SpeechTranscript> transcripts = await service
        .transcribe()
        .toList();

    expect(transcripts, hasLength(2));
    expect(transcripts.first.text, 'hello');
    expect(transcripts.first.isFinal, isFalse);
    expect(transcripts.last.text, 'hello world');
    expect(transcripts.last.isFinal, isTrue);
    // The model coordinates sent to the native side name Fluid Speech Mini.
    final MethodCall start = calls.firstWhere(
      (MethodCall call) => call.method == 'start',
    );
    final Map<Object?, Object?> args = start.arguments as Map<Object?, Object?>;
    expect(
      args['modelUrl'],
      contains('FluidVoice-Labs/fluid-speech-mini-gguf'),
    );
    expect(args['modelFile'], PlatformSpeechToTextService.modelFileName);
    expect(args['language'], 'en');
    // The microphone is released when the utterance ends.
    expect(calls.map((MethodCall call) => call.method), contains('stop'));
  });

  test('ignores events that are not a transcript map', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, (MethodCall call) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          events,
          MockStreamHandler.inline(
            onListen: (Object? arguments, MockStreamHandlerEventSink sink) {
              sink.success('not a map');
              sink.success(<String, Object?>{'text': 42});
              sink.success(<String, Object?>{'text': 'ok', 'isFinal': true});
              sink.endOfStream();
            },
          ),
        );

    final PlatformSpeechToTextService service = PlatformSpeechToTextService();
    final List<SpeechTranscript> transcripts = await service
        .transcribe()
        .toList();

    expect(transcripts, hasLength(1));
    expect(transcripts.single.text, 'ok');
  });
}
