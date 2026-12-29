import '../../core/errors/app_exception.dart';
import '../../domain/ports/speech_to_text.dart';

/// An in-memory [SpeechToTextService] so tests (and keyless runs) exercise the
/// voice flow without a microphone, a model or a platform channel.
///
/// It reports **unavailable** by default, so the assistant's existing behaviour
/// is unchanged unless a test opts in.
class FakeSpeechToTextService implements SpeechToTextService {
  FakeSpeechToTextService({
    this.available = false,
    List<SpeechTranscript>? transcripts,
    this.failure,
  }) : _transcripts = <SpeechTranscript>[...?transcripts];

  bool available;

  /// When set, [transcribe] throws it (to exercise the error state).
  AppException? failure;

  final List<SpeechTranscript> _transcripts;

  /// How many times [transcribe] was called.
  int starts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<SpeechTranscript> transcribe() async* {
    starts++;
    final AppException? error = failure;
    if (error != null) {
      throw error;
    }
    for (final SpeechTranscript transcript in _transcripts) {
      yield transcript;
      await Future<void>.delayed(Duration.zero);
    }
  }
}
