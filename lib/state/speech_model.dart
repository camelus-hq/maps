import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../domain/entities/speech_model.dart';
import '../domain/ports/speech_engine.dart';
import '../domain/ports/speech_model_store.dart';
import 'ports.dart';

/// Where the on-device speech model's setup has got to, as one explicit state.
enum SpeechSetupStage {
  /// Nothing is running; the preflight (if any) says what is needed.
  idle,

  /// A preflight is running.
  checking,

  /// The model is downloading (or resuming a partial one).
  downloading,

  /// The model is installed and every precondition for transcription is met.
  ready,

  /// The last preflight or download failed; [SpeechSetupState.error] says why.
  error,
}

/// Immutable setup state surfaced to the UI and the commands.
class SpeechSetupState {
  const SpeechSetupState({
    this.stage = SpeechSetupStage.idle,
    this.preflight,
    this.installed = false,
    this.received = 0,
    this.total = 0,
    this.error,
  });

  final SpeechSetupStage stage;

  /// The latest preflight, or `null` before one has run.
  final SpeechPreflight? preflight;

  /// Whether the model file is installed.
  final bool installed;

  /// Bytes downloaded (including a resumed prefix).
  final int received;

  /// Expected total bytes, or `0` when unknown.
  final int total;

  final AppException? error;

  /// The preflight, or an empty one before it has run.
  SpeechPreflight get checks => preflight ?? const SpeechPreflight();

  bool get isDownloading => stage == SpeechSetupStage.downloading;

  /// `0..1` while the total is known, else `null`.
  double? get fraction => total > 0 ? (received / total).clamp(0.0, 1.0) : null;

  SpeechSetupState copyWith({
    SpeechSetupStage? stage,
    SpeechPreflight? preflight,
    bool? installed,
    int? received,
    int? total,
    AppException? error,
    bool clearError = false,
  }) => SpeechSetupState(
    stage: stage ?? this.stage,
    preflight: preflight ?? this.preflight,
    installed: installed ?? this.installed,
    received: received ?? this.received,
    total: total ?? this.total,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Runs the speech-model preflight and drives its download.
///
/// The preflight answers four questions separately — is the recogniser runtime
/// in this build, may the microphone be used, is there room, and is the model
/// file complete — so the UI can show exactly what is missing and offer the one
/// action that helps. Beyond the model's own size, a fifth of headroom is
/// required before a download starts.
class SpeechSetupController extends Notifier<SpeechSetupState> {
  StreamSubscription<SpeechDownloadProgress>? _download;

  /// The headroom over the model's size the storage check insists on.
  static const double storageHeadroom = 1.2;

  @override
  SpeechSetupState build() {
    ref.onDispose(() {
      final StreamSubscription<SpeechDownloadProgress>? download = _download;
      _download = null;
      unawaited(download?.cancel());
    });
    return const SpeechSetupState();
  }

  /// Runs the preflight and returns it. Cheap enough to call whenever the setup
  /// surface opens; a no-op while a download is running.
  Future<SpeechPreflight> refresh() async {
    if (state.isDownloading) {
      return state.checks;
    }
    final SpeechEngine engine = ref.read(speechEngineProvider);
    final SpeechModelStore store = ref.read(speechModelStoreProvider);
    state = state.copyWith(stage: SpeechSetupStage.checking, clearError: true);

    final SpeechRuntimeState runtime = await _safe(
      engine.runtime,
      SpeechRuntimeState.unknown,
    );
    final SpeechPermissionState permission = await _safe(
      engine.microphone,
      SpeechPermissionState.unknown,
    );
    final int? free = await _safe(engine.freeBytes, null);
    final bool installed = await _safe(store.isInstalled, false);
    final int partial = installed ? 0 : await _safe(store.partialBytes, 0);
    final SpeechModelProbe probe = await _safe(
      store.probe,
      const SpeechModelProbe(reachable: false),
    );

    final int total = probe.totalBytes > 0
        ? probe.totalBytes
        : store.info.approximateBytes;
    final SpeechPreflight preflight = _preflight(
      runtime: runtime,
      permission: permission,
      freeBytes: free,
      installed: installed,
      reachable: probe.reachable,
      requiredBytes: _requiredBytes(store.info),
    );
    if (!ref.mounted) {
      return preflight;
    }
    state = state.copyWith(
      stage: installed ? SpeechSetupStage.ready : SpeechSetupStage.idle,
      preflight: preflight,
      installed: installed,
      received: installed ? total : partial,
      total: total,
      clearError: true,
    );
    return preflight;
  }

  /// Starts (or resumes) the download. Completes when it finishes, fails or is
  /// cancelled — callers that should not wait (the UI, a command) drop the
  /// future.
  Future<void> download() async {
    if (state.isDownloading) {
      return;
    }
    // Announce the download before the first await, so a command that starts it
    // returns "downloading" and the UI shows feedback at once.
    state = state.copyWith(
      stage: SpeechSetupStage.downloading,
      received: 0,
      total: 0,
      clearError: true,
    );
    await _download?.cancel();
    final Completer<void> finished = Completer<void>();
    _download = ref
        .read(speechModelStoreProvider)
        .download()
        .listen(
          _onProgress,
          onError: (Object error) {
            _fail(error);
            if (!finished.isCompleted) {
              finished.complete();
            }
          },
          onDone: () {
            if (!finished.isCompleted) {
              finished.complete();
            }
          },
          cancelOnError: true,
        );
    await finished.future;
    _download = null;
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(speechModelInstalledProvider);
    // Pick the new preflight up (the model check now passes) — but keep a
    // failure's message on screen until the user retries.
    if (state.stage != SpeechSetupStage.error) {
      await refresh();
    }
  }

  /// Stops a running download. The partial file is kept, so [download] resumes.
  Future<void> cancel() async {
    final StreamSubscription<SpeechDownloadProgress>? download = _download;
    _download = null;
    await download?.cancel();
    if (state.isDownloading) {
      state = state.copyWith(stage: SpeechSetupStage.idle, clearError: true);
    }
    await refresh();
  }

  /// Deletes the installed model and any partial download.
  Future<void> remove() async {
    await _download?.cancel();
    _download = null;
    await ref.read(speechModelStoreProvider).remove();
    ref.invalidate(speechModelInstalledProvider);
    await refresh();
  }

  void _onProgress(SpeechDownloadProgress progress) {
    switch (progress.stage) {
      case SpeechModelStage.downloading:
        state = state.copyWith(
          stage: SpeechSetupStage.downloading,
          received: progress.received,
          total: progress.total,
        );
      case SpeechModelStage.ready:
        state = state.copyWith(
          stage: SpeechSetupStage.ready,
          installed: true,
          received: progress.received,
          total: progress.total,
          clearError: true,
        );
      case SpeechModelStage.failed:
        _fail(progress.error);
      case SpeechModelStage.missing:
      case SpeechModelStage.partial:
        break;
    }
  }

  void _fail(Object? error) {
    final AppException failure = error is AppException
        ? error
        : UnknownException(
            error == null ? 'The model download failed.' : '$error',
            cause: error,
          );
    state = state.copyWith(stage: SpeechSetupStage.error, error: failure);
  }

  int _requiredBytes(SpeechModelInfo info) {
    final int base = info.approximateBytes > 0 ? info.approximateBytes : 0;
    return (base * storageHeadroom).round();
  }

  SpeechPreflight _preflight({
    required SpeechRuntimeState runtime,
    required SpeechPermissionState permission,
    required int? freeBytes,
    required bool installed,
    required bool reachable,
    required int requiredBytes,
  }) {
    final List<SpeechCheck> checks = <SpeechCheck>[
      switch (runtime) {
        SpeechRuntimeState.available => const SpeechCheck(
          SpeechCheckKind.runtime,
          SpeechCheckState.pass,
        ),
        SpeechRuntimeState.unavailable => const SpeechCheck(
          SpeechCheckKind.runtime,
          SpeechCheckState.warn,
          detail: 'unavailable',
        ),
        SpeechRuntimeState.unknown => const SpeechCheck(
          SpeechCheckKind.runtime,
          SpeechCheckState.unknown,
        ),
      },
      switch (permission) {
        SpeechPermissionState.granted => const SpeechCheck(
          SpeechCheckKind.microphone,
          SpeechCheckState.pass,
        ),
        SpeechPermissionState.denied => const SpeechCheck(
          SpeechCheckKind.microphone,
          SpeechCheckState.warn,
          detail: 'denied',
        ),
        SpeechPermissionState.unknown => const SpeechCheck(
          SpeechCheckKind.microphone,
          SpeechCheckState.unknown,
        ),
      },
      if (freeBytes == null)
        const SpeechCheck(SpeechCheckKind.storage, SpeechCheckState.unknown)
      else if (freeBytes >= requiredBytes)
        SpeechCheck(
          SpeechCheckKind.storage,
          SpeechCheckState.pass,
          detail: '$freeBytes',
        )
      else
        SpeechCheck(
          SpeechCheckKind.storage,
          SpeechCheckState.fail,
          detail: '$freeBytes',
        ),
      SpeechCheck(
        SpeechCheckKind.network,
        reachable ? SpeechCheckState.pass : SpeechCheckState.fail,
      ),
      SpeechCheck(
        SpeechCheckKind.model,
        installed ? SpeechCheckState.pass : SpeechCheckState.fail,
        detail: installed ? null : 'absent',
      ),
    ];
    return SpeechPreflight(
      checks: checks,
      freeBytes: freeBytes,
      requiredBytes: requiredBytes,
    );
  }

  /// Runs a probe, never letting it throw: an unavailable probe reported as
  /// "unknown" is more honest than a failed preflight.
  static Future<T> _safe<T>(Future<T> Function() probe, T fallback) async {
    try {
      return await probe();
    } catch (_) {
      return fallback;
    }
  }
}

final NotifierProvider<SpeechSetupController, SpeechSetupState>
speechSetupProvider = NotifierProvider<SpeechSetupController, SpeechSetupState>(
  SpeechSetupController.new,
);

/// Whether the speech model is installed — a cheap file check for the settings
/// row, which must not run a network preflight just to render.
final FutureProvider<bool> speechModelInstalledProvider = FutureProvider<bool>(
  (Ref ref) => ref.watch(speechModelStoreProvider).isInstalled(),
);
