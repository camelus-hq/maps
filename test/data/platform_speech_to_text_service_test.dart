import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/ai/platform_speech_engine.dart';
import 'package:openmaps/data/ai/platform_speech_to_text_service.dart';
import 'package:openmaps/data/fakes/fake_speech_engine.dart';
import 'package:openmaps/data/fakes/fake_speech_model_store.dart';
import 'package:openmaps/domain/entities/speech_model.dart';
import 'package:openmaps/domain/ports/speech_to_text.dart';

/// The platform speech adapter: it drives the native Fluid Speech Mini binding
/// through channels (loading the model file the store installed) and, where that
/// binding is absent, reports itself unavailable instead of crashing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel control = MethodChannel(
    PlatformSpeechToTextService.controlChannel,
  );
  const EventChannel events = EventChannel(
    PlatformSpeechToTextService.transcriptChannel,
  );

  PlatformSpeechToTextService build({
    FakeSpeechModelStore? store,
    FakeSpeechEngine? engine,
  }) => PlatformSpeechToTextService(
    store: store ?? FakeSpeechModelStore(installed: true),
    engine:
        engine ??
        FakeSpeechEngine(
          runtimeState: SpeechRuntimeState.available,
          permission: SpeechPermissionState.granted,
        ),
  );

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(events, null);
  });

  test('is unavailable when no native binding answers', () async {
    final PlatformSpeechToTextService service = PlatformSpeechToTextService(
      store: FakeSpeechModelStore(installed: true),
      engine: PlatformSpeechEngine(),
    );
    expect(await service.isAvailable(), isFalse);
  });

  test(
    'is available with the runtime and the model (not the permission)',
    () async {
      Future<bool> available({
        String runtime = 'available',
        String permission = 'granted',
        bool installed = true,
      }) async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(control, (MethodCall call) async {
              return switch (call.method) {
                'runtime' => runtime,
                'microphonePermission' => permission,
                _ => null,
              };
            });
        return PlatformSpeechToTextService(
          store: FakeSpeechModelStore(installed: installed),
          engine: PlatformSpeechEngine(),
        ).isAvailable();
      }

      expect(await available(), isTrue);
      expect(
        await available(runtime: 'unavailable'),
        isFalse,
        reason: 'no recogniser runtime in this build',
      );
      expect(
        await available(installed: false),
        isFalse,
        reason: 'the model is not installed',
      );
      // The microphone is asked for when recording starts, so a not-yet-granted
      // permission must not hide the microphone from the user.
      expect(
        await available(permission: 'denied'),
        isTrue,
        reason: 'the permission is requested on start, not up front',
      );
    },
  );

  test('transcribe throws a typed error when the binding is absent', () async {
    await expectLater(
      build().transcribe().toList(),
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
    await expectLater(
      build().transcribe().toList(),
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
          return null;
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

    final List<SpeechTranscript> transcripts = await build()
        .transcribe()
        .toList();

    expect(transcripts, hasLength(2));
    expect(transcripts.first.text, 'hello');
    expect(transcripts.first.isFinal, isFalse);
    expect(transcripts.last.text, 'hello world');
    expect(transcripts.last.isFinal, isTrue);
    // The model file the store installed is handed to the native side.
    final MethodCall start = calls.firstWhere(
      (MethodCall call) => call.method == 'start',
    );
    final Map<Object?, Object?> args = start.arguments as Map<Object?, Object?>;
    expect(args['modelPath'], '/fake/${fluidSpeechMini.fileName}');
    expect(args['language'], 'en');
    // The microphone is released when the utterance ends.
    expect(calls.map((MethodCall call) => call.method), contains('stop'));
  });

  test('passes the development audio file to the native side', () async {
    MethodCall? start;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(control, (MethodCall call) async {
          if (call.method == 'start') {
            start = call;
          }
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          events,
          MockStreamHandler.inline(
            onListen: (Object? arguments, MockStreamHandlerEventSink sink) =>
                sink.endOfStream(),
          ),
        );

    await PlatformSpeechToTextService(
      store: FakeSpeechModelStore(installed: true),
      engine: FakeSpeechEngine(runtimeState: SpeechRuntimeState.available),
      audioFile: '/sdcard/jfk.wav',
    ).transcribe().toList();

    expect(start, isNotNull);
    expect(
      (start?.arguments as Map<Object?, Object?>?)?['audioFile'],
      '/sdcard/jfk.wav',
    );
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

    final List<SpeechTranscript> transcripts = await build()
        .transcribe()
        .toList();

    expect(transcripts, hasLength(1));
    expect(transcripts.single.text, 'ok');
  });
}
