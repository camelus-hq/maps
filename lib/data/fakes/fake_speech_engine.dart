import '../../domain/entities/speech_model.dart';
import '../../domain/ports/speech_engine.dart';

/// An in-memory [SpeechEngine] so tests (and keyless runs) exercise preflight
/// without a platform channel.
///
/// Defaults to the honest answer for a build with no native recogniser: an
/// unknown runtime, an unknown permission and an unknown free-space figure.
class FakeSpeechEngine implements SpeechEngine {
  FakeSpeechEngine({
    this.runtimeState = SpeechRuntimeState.unknown,
    this.permission = SpeechPermissionState.unknown,
    this.freeBytesValue,
  });

  SpeechRuntimeState runtimeState;
  SpeechPermissionState permission;
  int? freeBytesValue;

  @override
  Future<SpeechRuntimeState> runtime() async => runtimeState;

  @override
  Future<SpeechPermissionState> microphone() async => permission;

  @override
  Future<int?> freeBytes() async => freeBytesValue;
}
