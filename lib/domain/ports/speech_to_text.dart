/// A live transcription update from the on-device speech recogniser.
///
/// [isFinal] marks the end of an utterance (the recogniser has settled on the
/// text); a non-final update is the running hypothesis the UI shows while the
/// user is still speaking.
class SpeechTranscript {
  const SpeechTranscript({required this.text, required this.isFinal});

  final String text;
  final bool isFinal;

  /// A hard cap on the transcript length, so a runaway recogniser cannot grow
  /// the assistant state without bound.
  static const int maxLength = 2000;

  /// A trimmed, length-capped copy (never throws, tolerates hostile text).
  SpeechTranscript bounded() {
    final String trimmed = text.trim();
    return SpeechTranscript(
      text: trimmed.length <= maxLength
          ? trimmed
          : trimmed.substring(0, maxLength),
      isFinal: isFinal,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SpeechTranscript &&
      other.text == text &&
      other.isFinal == isFinal;

  @override
  int get hashCode => Object.hash(text, isFinal);

  @override
  String toString() =>
      'SpeechTranscript(${isFinal ? 'final' : 'partial'}, $text)';
}

/// Turns microphone audio into text — the speech-to-text half of the voice
/// assistant, kept behind a port so the recogniser is swappable and the app runs
/// without it.
///
/// The concrete adapter is `lib/data/ai/platform_speech_to_text_service.dart`,
/// which drives the **Fluid Speech Mini** GGUF model (parakeet.cpp) through a
/// platform channel. Where that runtime is absent the service reports
/// [isAvailable] `false` and the assistant stays usable by typing; nothing ever
/// throws past this boundary.
abstract interface class SpeechToTextService {
  /// Whether on-device transcription can run here (the model and its runtime are
  /// present and the microphone may be used). Best-effort: a probe failure is
  /// reported as `false`, never thrown.
  Future<bool> isAvailable();

  /// Streams transcription updates for one utterance. The stream ends when the
  /// value is cancelled (the caller stops listening). A microphone-permission
  /// refusal or a model/runtime failure surfaces as a typed `AppException` on
  /// the stream, which the caller shows as an error state.
  Stream<SpeechTranscript> transcribe();
}
