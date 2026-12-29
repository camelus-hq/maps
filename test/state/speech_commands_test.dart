import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_speech_engine.dart';
import 'package:openmaps/data/fakes/fake_speech_model_store.dart';
import 'package:openmaps/domain/entities/speech_model.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/ports.dart';

/// The voice-model setup is drivable end to end by an agent: preflight, download,
/// cancel and remove are all command ids.
void main() {
  late FakeSpeechModelStore store;
  late FakeSpeechEngine engine;

  setUp(() {
    store = FakeSpeechModelStore();
    engine = FakeSpeechEngine(
      runtimeState: SpeechRuntimeState.available,
      permission: SpeechPermissionState.granted,
      freeBytesValue: fluidSpeechMini.approximateBytes * 3,
    );
  });

  ProviderContainer build() => ProviderContainer(
    overrides: <Override>[
      speechModelStoreProvider.overrideWithValue(store),
      speechEngineProvider.overrideWithValue(engine),
    ],
  );

  Future<Map<String, Object?>> run(
    ProviderContainer container,
    String id, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async =>
      await container.read(commandRegistryProvider).dispatch(id, params)
          as Map<String, Object?>;

  test('speech.state is a read-only snapshot', () async {
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    final Map<String, Object?> state = await run(container, 'speech.state');

    expect(state['stage'], 'idle');
    expect(state['installed'], isFalse);
    expect(state['model'], isA<Map<String, Object?>>());
    expect(
      (state['model']! as Map<String, Object?>)['name'],
      'Fluid Speech Mini',
    );
    // No probe ran: reading the state must be free.
    expect(store.probeCalls, 0);
  });

  test('speech.preflight runs the checks and reports each kind', () async {
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    final Map<String, Object?> state = await run(container, 'speech.preflight');

    final List<Map<String, Object?>> checks = <Map<String, Object?>>[
      for (final Object? entry in state['checks']! as List<Object?>)
        entry! as Map<String, Object?>,
    ];
    expect(
      checks.map((Map<String, Object?> c) => c['kind']),
      containsAll(<String>[
        'runtime',
        'microphone',
        'storage',
        'network',
        'model',
      ]),
    );
    expect(state['canDownload'], isTrue);
    expect(state['canTranscribe'], isFalse);
    expect(state['requiredBytes'], greaterThan(0));
    expect(store.probeCalls, 1);
  });

  test('speech.download drives the model to ready', () async {
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    final Map<String, Object?> started = await run(
      container,
      'speech.download',
    );
    expect(started['stage'], 'downloading');

    await pumpEventQueue();
    await pumpEventQueue();

    final Map<String, Object?> done = await run(container, 'speech.state');
    expect(done['installed'], isTrue);
    expect(done['stage'], 'ready');
    expect(done['canTranscribe'], isTrue);
  });

  test('speech.cancel keeps the partial for a resume', () async {
    store.chunks = 200;
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    await run(container, 'speech.download');
    await pumpEventQueue();

    final Map<String, Object?> cancelled = await run(
      container,
      'speech.cancel',
    );

    expect(cancelled['stage'], 'idle');
    expect(cancelled['installed'], isFalse);
    expect(cancelled['receivedBytes'], greaterThan(0));
  });

  test('speech.remove deletes the model', () async {
    store.installed = true;
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    final Map<String, Object?> removed = await run(container, 'speech.remove');

    expect(store.removeCalls, 1);
    expect(removed['installed'], isFalse);
  });
}
