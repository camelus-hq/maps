import 'package:flutter/services.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/ports/speech_to_text.dart';

/// On-device speech-to-text driven by the **Fluid Speech Mini** GGUF model
/// (FluidVoice-Labs, CC BY 4.0) running under parakeet.cpp on the device.
///
/// The Dart side owns the contract; the native side (Android: a Kotlin
/// `MethodChannel` handler plus the parakeet.cpp runtime, built for the target
/// ABI) owns the audio capture and the inference:
///
/// * `MethodChannel('openmaps/speech')`
///   - `isAvailable` → `bool` (the model file and its runtime are present)
///   - `start` `{modelUrl, modelFile, language}` → loads the model and begins
///     streaming microphone audio
///   - `stop` → ends the current utterance and releases the microphone
/// * `EventChannel('openmaps/speech/transcripts')`
///   - emits `{ "text": String, "isFinal": bool }` while listening
///
/// Where that runtime is absent (desktop/web, or an Android build without the
/// binding) [isAvailable] is `false` and [transcribe] fails with an explicit
/// [UnsupportedException]; the assistant stays usable by typing and nothing ever
/// crashes through this boundary.
class PlatformSpeechToTextService implements SpeechToTextService {
  PlatformSpeechToTextService({
    MethodChannel? control,
    EventChannel? transcripts,
  }) : _control = control ?? const MethodChannel(controlChannel),
       _transcripts = transcripts ?? const EventChannel(transcriptChannel);

  static const String controlChannel = 'openmaps/speech';
  static const String transcriptChannel = 'openmaps/speech/transcripts';

  /// The model this service loads: Fluid Speech Mini (GGUF), CC BY 4.0, by
  /// FluidVoice. It is downloaded to app storage rather than bundled (347 MB);
  /// the native side fetches [modelUrl] into [modelFileName] once, then loads it
  /// from disk. Built on NVIDIA Parakeet TDT 0.6B v3 and Moondream Parakeet
  /// Ultra (both CC BY 4.0).
  static const String modelFileName = 'fluid-speech-mini-q2k-q4k.gguf';
  static const String modelUrl =
      'https://huggingface.co/FluidVoice-Labs/fluid-speech-mini-gguf/resolve/main/fluid-speech-mini-q2k-q4k.gguf';

  /// Fluid Speech Mini is English-only.
  static const String language = 'en';

  final MethodChannel _control;
  final EventChannel _transcripts;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _control.invokeMethod<bool>('isAvailable') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Stream<SpeechTranscript> transcribe() async* {
    try {
      await _control.invokeMethod<void>('start', <String, Object?>{
        'modelUrl': modelUrl,
        'modelFile': modelFileName,
        'language': language,
      });
    } on MissingPluginException {
      throw _unsupported;
    } on PlatformException catch (error) {
      throw _asAppException(error);
    }

    try {
      await for (final Object? event in _transcripts.receiveBroadcastStream()) {
        final SpeechTranscript? transcript = _parse(event);
        if (transcript != null) {
          yield transcript.bounded();
        }
      }
    } on MissingPluginException {
      throw _unsupported;
    } on PlatformException catch (error) {
      throw _asAppException(error);
    } finally {
      try {
        await _control.invokeMethod<void>('stop');
      } catch (_) {
        // Best-effort teardown: the utterance is over either way.
      }
    }
  }

  static const UnsupportedException _unsupported = UnsupportedException(
    'On-device speech is not available in this build.',
  );

  static SpeechTranscript? _parse(Object? event) {
    if (event is! Map) {
      return null;
    }
    final Object? text = event['text'];
    if (text is! String) {
      return null;
    }
    return SpeechTranscript(text: text, isFinal: event['isFinal'] == true);
  }

  static AppException _asAppException(PlatformException error) {
    final String? message = error.message;
    return switch (error.code) {
      'permission' => const ValidationException(
        'Microphone permission is required for voice input.',
      ),
      'unavailable' => _unsupported,
      _ =>
        message == null || message.isEmpty
            ? const UnknownException('Speech recognition failed.')
            : UnknownException(message),
    };
  }
}
