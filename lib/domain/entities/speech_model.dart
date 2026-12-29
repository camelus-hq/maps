/// The on-device speech model the assistant transcribes with: what it is, where
/// its setup has got to, and what still blocks it.
///
/// Pure data (no Flutter, no HTTP), so the UI, the commands and the store all
/// speak the same vocabulary.
library;

/// The model the assistant transcribes with.
class SpeechModelInfo {
  const SpeechModelInfo({
    required this.name,
    required this.fileName,
    this.approximateBytes = 0,
  });

  /// Display name.
  final String name;

  /// The file the model is stored as, inside the app's support directory.
  final String fileName;

  /// The advertised download size, for the UI before the server is asked for
  /// the real `Content-Length`. `0` when unknown.
  final int approximateBytes;

  /// The size the UI shows as a rough figure when the exact one is unknown.
  String get approximateSizeLabel {
    if (approximateBytes <= 0) {
      return '';
    }
    final int mb = (approximateBytes / (1024 * 1024)).round();
    return '$mb MB';
  }
}

/// Fluid Speech Mini (GGUF) by FluidVoice — 347 MB, CC BY 4.0, English-only.
/// Built on NVIDIA Parakeet TDT 0.6B v3 and Moondream Parakeet Ultra (both
/// CC BY 4.0). Runs under parakeet.cpp on the device.
const SpeechModelInfo fluidSpeechMini = SpeechModelInfo(
  name: 'Fluid Speech Mini',
  fileName: 'fluid-speech-mini-q2k-q4k.gguf',
  approximateBytes: 347 * 1024 * 1024,
);

/// How far the model's setup has got.
enum SpeechModelStage {
  /// No file yet (or only a stale partial that is not worth resuming).
  missing,

  /// A partial download exists and can be resumed.
  partial,

  /// A download is running.
  downloading,

  /// The complete model file is installed.
  ready,

  /// The last attempt failed; [SpeechDownloadProgress.error] carries why.
  failed,
}

/// One progress update from the model store.
class SpeechDownloadProgress {
  const SpeechDownloadProgress({
    required this.stage,
    this.received = 0,
    this.total = 0,
    this.error,
  });

  final SpeechModelStage stage;

  /// Bytes written so far (including a resumed prefix).
  final int received;

  /// Expected total bytes, or `0` when the server did not say.
  final int total;

  /// Set only for [SpeechModelStage.failed].
  final Object? error;

  /// `0..1` while the total is known, else `null` (an indeterminate bar).
  double? get fraction => total > 0 ? (received / total).clamp(0.0, 1.0) : null;

  @override
  String toString() =>
      'SpeechDownloadProgress(${stage.name}, $received/$total)';
}

/// Whether the on-device recogniser runtime is present in this build.
enum SpeechRuntimeState { available, unavailable, unknown }

/// The microphone permission, queried without prompting.
enum SpeechPermissionState { granted, denied, unknown }

/// What the source said when probed.
class SpeechModelProbe {
  const SpeechModelProbe({required this.reachable, this.totalBytes = 0});

  final bool reachable;

  /// The `Content-Length` the server reported, or `0` when it did not.
  final int totalBytes;
}

/// One precondition of on-device transcription.
enum SpeechCheckKind {
  /// The recogniser runtime is present in this build.
  runtime,

  /// The microphone permission is granted.
  microphone,

  /// There is room on the device for the model.
  storage,

  /// The model source can be reached.
  network,

  /// The model file is installed and complete.
  model,
}

enum SpeechCheckState {
  /// The precondition holds.
  pass,

  /// It does not block setup, but transcription may suffer (or a check could
  /// not be run).
  warn,

  /// It blocks the action it applies to.
  fail,

  /// It could not be determined (usually because the native binding is absent).
  unknown,
}

/// One preflight result. [detail] is machine-readable diagnostics (a platform
/// error code, a byte count, an HTTP status) kept for tests and bug reports;
/// the UI localizes from [kind] and [state].
class SpeechCheck {
  const SpeechCheck(this.kind, this.state, {this.detail});

  final SpeechCheckKind kind;
  final SpeechCheckState state;
  final String? detail;

  @override
  String toString() => 'SpeechCheck(${kind.name}, ${state.name})';
}

/// The result of preflighting on-device transcription.
class SpeechPreflight {
  const SpeechPreflight({
    this.checks = const <SpeechCheck>[],
    this.freeBytes,
    this.requiredBytes = 0,
  });

  final List<SpeechCheck> checks;

  /// Free space on the model's volume, when it could be determined.
  final int? freeBytes;

  /// The space the model needs (its own size plus a working margin); `0` when
  /// the store did not report one.
  final int requiredBytes;

  SpeechCheckState stateOf(SpeechCheckKind kind) {
    for (final SpeechCheck check in checks) {
      if (check.kind == kind) {
        return check.state;
      }
    }
    return SpeechCheckState.unknown;
  }

  SpeechCheck? checkOf(SpeechCheckKind kind) {
    for (final SpeechCheck check in checks) {
      if (check.kind == kind) {
        return check;
      }
    }
    return null;
  }

  /// Whether the model file is installed and complete.
  bool get modelReady =>
      stateOf(SpeechCheckKind.model) == SpeechCheckState.pass;

  /// Whether a download may start (room and reachable source).
  bool get canDownload =>
      stateOf(SpeechCheckKind.storage) != SpeechCheckState.fail &&
      stateOf(SpeechCheckKind.network) != SpeechCheckState.fail;

  /// Whether transcription can run right now (every hard precondition met).
  bool get canTranscribe =>
      modelReady &&
      stateOf(SpeechCheckKind.runtime) == SpeechCheckState.pass &&
      stateOf(SpeechCheckKind.microphone) == SpeechCheckState.pass;
}
