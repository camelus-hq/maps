import '../../core/errors/app_exception.dart';
import '../../domain/entities/speech_model.dart';
import '../../domain/ports/speech_model_store.dart';

/// An in-memory [SpeechModelStore] so tests (and keyless runs) exercise the
/// download flow without a network or the filesystem.
class FakeSpeechModelStore implements SpeechModelStore {
  FakeSpeechModelStore({
    this.info = fluidSpeechMini,
    this.installed = false,
    this.partial = 0,
    this.reachable = true,
    this.totalBytes = 0,
    this.failure,
    this.chunks = 4,
  });

  @override
  final SpeechModelInfo info;

  /// Whether the model file is present.
  bool installed;

  /// Bytes already in the partial file.
  int partial;

  bool reachable;

  /// The size the probe reports (`0` means "the server did not say").
  int totalBytes;

  /// When set, [download] fails with it after the first progress update.
  AppException? failure;

  /// How many progress updates [download] emits before finishing.
  int chunks;

  int probeCalls = 0;
  int downloadCalls = 0;
  int removeCalls = 0;
  bool cancelled = false;

  @override
  Future<String> filePath() async => '/fake/${info.fileName}';

  @override
  Future<bool> isInstalled() async => installed;

  @override
  Future<int> partialBytes() async => installed ? 0 : partial;

  @override
  Future<SpeechModelProbe> probe() async {
    probeCalls++;
    final int total = totalBytes > 0 ? totalBytes : info.approximateBytes;
    return SpeechModelProbe(reachable: reachable, totalBytes: total);
  }

  @override
  Stream<SpeechDownloadProgress> download() async* {
    downloadCalls++;
    final int total = totalBytes > 0 ? totalBytes : info.approximateBytes;
    int received = installed ? total : partial;
    yield SpeechDownloadProgress(
      stage: SpeechModelStage.downloading,
      received: received,
      total: total,
    );
    final AppException? error = failure;
    if (error != null) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: received,
        total: total,
        error: error,
      );
      return;
    }
    final int steps = chunks <= 0 ? 1 : chunks;
    final int perStep = total > 0 ? (total - received) ~/ steps : 0;
    for (int i = 0; i < steps; i++) {
      await Future<void>.delayed(Duration.zero);
      if (cancelled) {
        partial = received;
        return;
      }
      received += perStep;
      // Mirror a real store: the bytes on disk keep up with the progress.
      partial = received;
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.downloading,
        received: received,
        total: total,
      );
    }
    installed = true;
    partial = 0;
    yield SpeechDownloadProgress(
      stage: SpeechModelStage.ready,
      received: total,
      total: total,
    );
  }

  @override
  Future<void> remove() async {
    removeCalls++;
    installed = false;
    partial = 0;
  }
}
