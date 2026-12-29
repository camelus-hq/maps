import '../entities/speech_model.dart';

/// Owns the on-device speech model file: where it lives, whether it is complete,
/// and downloading it (resumably).
///
/// Implemented by `lib/data/ai/http_speech_model_store.dart` (HTTP + the app's
/// support directory) and by an in-memory fake for tests and keyless runs.
abstract interface class SpeechModelStore {
  /// What the model is (name, file name, advertised size).
  SpeechModelInfo get info;

  /// The absolute path the model file lives at (or would).
  Future<String> filePath();

  /// Whether the complete model file is installed.
  Future<bool> isInstalled();

  /// Bytes already downloaded into the resumable partial file (`0` when none).
  Future<int> partialBytes();

  /// Asks the source what it would send: reachable, and how many bytes.
  Future<SpeechModelProbe> probe();

  /// Downloads the model, resuming a partial file when one exists, and emits
  /// progress until [SpeechModelStage.ready] (or [SpeechModelStage.failed]).
  ///
  /// The file is only moved into place after it is complete, so a cancelled or
  /// failed download never looks installed.
  Stream<SpeechDownloadProgress> download();

  /// Deletes the installed and any partial file.
  Future<void> remove();
}
