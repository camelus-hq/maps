import 'package:flutter/services.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/speech_model.dart';
import '../../domain/ports/speech_engine.dart';
import '../../domain/ports/speech_model_store.dart';
import '../../domain/ports/speech_to_text.dart';

/// On-device speech-to-text driven by the **Fluid Speech Mini** GGUF model
/// (FluidVoice-Labs, CC BY 4.0) running under parakeet.cpp on the device.
///
/// This service owns the *recognition*; [SpeechModelStore] owns the model file
/// and [SpeechEngine] answers the preflight questions, so each precondition can
/// be reported (and fixed) on its own. Availability is therefore: the runtime is
/// present, the microphone is allowed, and the model file is installed.
///
/// The native side (Android: a Kotlin `MethodChannel` handler plus the
/// parakeet.cpp runtime, built for the target ABI) owns the audio capture and
/// the inference:
///
/// * `MethodChannel('openmaps/speech')`
///   - `start` `{modelPath, language}` → loads the model and begins streaming
///     microphone audio
///   - `stop` → ends the current utterance and releases the microphone
/// * `EventChannel('openmaps/speech/transcripts')`
///   - emits `{ "text": String, "isFinal": bool }` while listening
///
/// Where that runtime is absent, [isAvailable] is `false` and [transcribe] fails
/// with an explicit [UnsupportedException]; the assistant stays usable by typing
/// and nothing ever crashes through this boundary.
class PlatformSpeechToTextService implements SpeechToTextService {
  PlatformSpeechToTextService({
    required this.store,
    required this.engine,
    this.audioFile = '',
    MethodChannel? control,
    EventChannel? transcripts,
  }) : _control = control ?? const MethodChannel(controlChannel),
       _transcripts = transcripts ?? const EventChannel(transcriptChannel);

  static const String controlChannel = 'openmaps/speech';
  static const String transcriptChannel = 'openmaps/speech/transcripts';

  /// The installed model file to load.
  final SpeechModelStore store;

  /// The runtime and free-space preconditions.
  final SpeechEngine engine;

  /// Development-only: a 16 kHz mono WAV the engine transcribes instead of the
  /// microphone, so the recognition path can be exercised without speaking
  /// (`--dart-define=SPEECH_AUDIO_FILE=…`; always empty in a product build).
  final String audioFile;

  /// Fluid Speech Mini is English-only.
  static const String language = 'en';

  final MethodChannel _control;
  final EventChannel _transcripts;

  @override
  Future<bool> isAvailable() async {
    try {
      // The microphone permission is deliberately *not* required here: recording
      // asks for it when it starts, so a build with the engine and the model
      // offers the microphone instead of reporting itself missing before the user
      // has had a chance to allow it.
      if (await engine.runtime() != SpeechRuntimeState.available) {
        return false;
      }
      return await store.isInstalled();
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<SpeechTranscript> transcribe() async* {
    final String modelPath;
    try {
      modelPath = await store.filePath();
    } catch (error) {
      throw UnknownException(
        'Could not locate the speech model.',
        cause: error,
      );
    }
    try {
      await _control.invokeMethod<void>('start', <String, Object?>{
        'modelPath': modelPath,
        'language': language,
        if (audioFile.isNotEmpty) 'audioFile': audioFile,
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
