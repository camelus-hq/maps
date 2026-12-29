import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/fakes/fake_speech_engine.dart';
import 'package:openmaps/data/fakes/fake_speech_model_store.dart';
import 'package:openmaps/domain/entities/speech_model.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/speech_model.dart';

/// The voice-model preflight and its download, as one explicit state machine.
void main() {
  late FakeSpeechModelStore store;
  late FakeSpeechEngine engine;

  setUp(() {
    store = FakeSpeechModelStore();
    engine = FakeSpeechEngine();
  });

  ProviderContainer build() => ProviderContainer(
    overrides: <Override>[
      speechModelStoreProvider.overrideWithValue(store),
      speechEngineProvider.overrideWithValue(engine),
    ],
  );

  group('preflight', () {
    test('reports every precondition and allows a download', () async {
      engine
        ..runtimeState = SpeechRuntimeState.available
        ..permission = SpeechPermissionState.granted
        ..freeBytesValue = fluidSpeechMini.approximateBytes * 3;
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      final SpeechPreflight preflight = await container
          .read(speechSetupProvider.notifier)
          .refresh();

      expect(preflight.stateOf(SpeechCheckKind.runtime), SpeechCheckState.pass);
      expect(
        preflight.stateOf(SpeechCheckKind.microphone),
        SpeechCheckState.pass,
      );
      expect(preflight.stateOf(SpeechCheckKind.storage), SpeechCheckState.pass);
      expect(preflight.stateOf(SpeechCheckKind.network), SpeechCheckState.pass);
      expect(preflight.stateOf(SpeechCheckKind.model), SpeechCheckState.fail);
      expect(preflight.canDownload, isTrue);
      expect(
        preflight.canTranscribe,
        isFalse,
        reason: 'the model is not installed yet',
      );

      final SpeechSetupState state = container.read(speechSetupProvider);
      expect(state.stage, SpeechSetupStage.idle);
      expect(state.installed, isFalse);
      expect(state.total, fluidSpeechMini.approximateBytes);
    });

    test('a missing recogniser runtime warns instead of blocking', () async {
      engine
        ..runtimeState = SpeechRuntimeState.unavailable
        ..permission = SpeechPermissionState.unknown
        ..freeBytesValue = null;
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      final SpeechPreflight preflight = await container
          .read(speechSetupProvider.notifier)
          .refresh();

      expect(
        preflight.stateOf(SpeechCheckKind.runtime),
        SpeechCheckState.warn,
        reason: 'the model can still be pre-downloaded',
      );
      expect(
        preflight.stateOf(SpeechCheckKind.microphone),
        SpeechCheckState.unknown,
      );
      expect(
        preflight.stateOf(SpeechCheckKind.storage),
        SpeechCheckState.unknown,
      );
      expect(preflight.canDownload, isTrue);
      expect(preflight.canTranscribe, isFalse);
    });

    test('too little room blocks the download', () async {
      engine
        ..runtimeState = SpeechRuntimeState.available
        ..permission = SpeechPermissionState.granted
        ..freeBytesValue = 1024; // nowhere near enough
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      final SpeechPreflight preflight = await container
          .read(speechSetupProvider.notifier)
          .refresh();

      expect(preflight.stateOf(SpeechCheckKind.storage), SpeechCheckState.fail);
      expect(preflight.canDownload, isFalse);
      expect(
        preflight.requiredBytes,
        greaterThan(fluidSpeechMini.approximateBytes),
      );
    });

    test('an unreachable source blocks the download', () async {
      store.reachable = false;
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      final SpeechPreflight preflight = await container
          .read(speechSetupProvider.notifier)
          .refresh();

      expect(preflight.stateOf(SpeechCheckKind.network), SpeechCheckState.fail);
      expect(preflight.canDownload, isFalse);
    });

    test('an installed model with a runtime is ready to transcribe', () async {
      store.installed = true;
      engine
        ..runtimeState = SpeechRuntimeState.available
        ..permission = SpeechPermissionState.granted
        ..freeBytesValue = fluidSpeechMini.approximateBytes * 2;
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      final SpeechPreflight preflight = await container
          .read(speechSetupProvider.notifier)
          .refresh();

      expect(preflight.modelReady, isTrue);
      expect(preflight.canTranscribe, isTrue);
      expect(container.read(speechSetupProvider).stage, SpeechSetupStage.ready);
      expect(container.read(speechSetupProvider).installed, isTrue);
    });

    test('a resume-ready partial is reported as progress', () async {
      store.partial = 100 * 1024 * 1024;
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      await container.read(speechSetupProvider.notifier).refresh();

      final SpeechSetupState state = container.read(speechSetupProvider);
      expect(state.installed, isFalse);
      expect(state.received, 100 * 1024 * 1024);
      expect(state.fraction, closeTo(100 / 347, 0.05));
    });
  });

  group('download', () {
    test('streams progress and ends ready', () async {
      final ProviderContainer container = build();
      addTearDown(container.dispose);
      final List<SpeechSetupStage> stages = <SpeechSetupStage>[];
      container.listen<SpeechSetupState>(
        speechSetupProvider,
        (SpeechSetupState? _, SpeechSetupState next) => stages.add(next.stage),
      );

      await container.read(speechSetupProvider.notifier).download();

      final SpeechSetupState state = container.read(speechSetupProvider);
      expect(state.installed, isTrue);
      expect(state.stage, SpeechSetupStage.ready);
      expect(state.received, fluidSpeechMini.approximateBytes);
      expect(
        stages,
        contains(SpeechSetupStage.downloading),
        reason: 'progress is reported while it runs',
      );
      // The installed flag is re-read for the settings row.
      expect(await container.read(speechModelInstalledProvider.future), isTrue);
    });

    test('a failed download is an error state, never a crash', () async {
      store.failure = const NetworkException('Connection lost');
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      await container.read(speechSetupProvider.notifier).download();

      final SpeechSetupState state = container.read(speechSetupProvider);
      expect(state.stage, SpeechSetupStage.error);
      expect(state.error, isA<NetworkException>());
      expect(state.installed, isFalse);
    });

    test('cancelling keeps the partial so the next download resumes', () async {
      store.chunks = 200;
      final ProviderContainer container = build();
      addTearDown(container.dispose);
      final SpeechSetupController controller = container.read(
        speechSetupProvider.notifier,
      );

      unawaited(controller.download());
      await pumpEventQueue();
      expect(container.read(speechSetupProvider).isDownloading, isTrue);

      await controller.cancel();

      final SpeechSetupState state = container.read(speechSetupProvider);
      expect(state.stage, SpeechSetupStage.idle);
      expect(state.installed, isFalse);
      expect(store.partial, greaterThan(0));
      // The partial size is read back so the UI can offer a resume.
      expect(state.received, store.partial);
    });

    test('remove deletes the installed model', () async {
      store.installed = true;
      final ProviderContainer container = build();
      addTearDown(container.dispose);

      await container.read(speechSetupProvider.notifier).remove();

      expect(store.removeCalls, 1);
      final SpeechSetupState state = container.read(speechSetupProvider);
      expect(state.installed, isFalse);
      expect(state.stage, SpeechSetupStage.idle);
    });

    test('refresh does not disturb a running download', () async {
      store.chunks = 100;
      final ProviderContainer container = build();
      addTearDown(container.dispose);
      final SpeechSetupController controller = container.read(
        speechSetupProvider.notifier,
      );

      unawaited(controller.download());
      await pumpEventQueue();
      final int before = store.probeCalls;

      await controller.refresh();

      expect(store.probeCalls, before, reason: 'no probe while downloading');
      expect(container.read(speechSetupProvider).isDownloading, isTrue);

      await controller.cancel();
    });
  });
}
