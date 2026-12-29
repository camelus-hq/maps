import '../entities/speech_model.dart';

/// The device side of on-device transcription: whether the recogniser runtime is
/// present, whether the microphone may be used, and how much room the model's
/// volume has.
///
/// Kept separate from [SpeechToTextService] so preflight can report each
/// precondition on its own, and so a build without the native binding degrades
/// to `unknown`/`unavailable` instead of failing.
abstract interface class SpeechEngine {
  /// Whether the native recogniser is present in this build of the app.
  Future<SpeechRuntimeState> runtime();

  /// The microphone permission state, without prompting the user.
  Future<SpeechPermissionState> microphone();

  /// Free bytes on the volume the model is stored on, or `null` when it cannot
  /// be determined (no native binding, or the platform does not report it).
  Future<int?> freeBytes();
}
