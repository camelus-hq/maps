import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/fakes/fake_speech_engine.dart';
import 'package:openmaps/data/fakes/fake_speech_model_store.dart';
import 'package:openmaps/domain/entities/speech_model.dart';
import 'package:openmaps/features/assistant/widgets/speech_model_sheet.dart';
import 'package:openmaps/state/ports.dart';

/// The voice-model setup sheet: it reports each preflight check and drives the
/// download, so the user can see exactly what stands between them and voice
/// input — and fix it.
void main() {
  late FakeSpeechModelStore store;
  late FakeSpeechEngine engine;

  setUp(() {
    store = FakeSpeechModelStore();
    engine = FakeSpeechEngine(
      runtimeState: SpeechRuntimeState.available,
      permission: SpeechPermissionState.granted,
      freeBytesValue: 2 * 1024 * 1024 * 1024,
    );
  });

  ProviderContainer build() => ProviderContainer(
    overrides: <Override>[
      speechModelStoreProvider.overrideWithValue(store),
      speechEngineProvider.overrideWithValue(engine),
    ],
  );

  /// The sheet has no endless animation, but a download keeps resolving futures:
  /// pump a bounded number of frames so the fake clock advances.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> pumpSheet(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: SpeechModelSheet())),
      ),
    );
    await settle(tester);
  }

  testWidgets('reports every preflight check and offers the download', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    await pumpSheet(tester, container);

    expect(find.text('Offline voice model'), findsOneWidget);
    for (final String label in <String>[
      'Speech engine',
      'Microphone access',
      'Storage space',
      'Download source',
      'Model file',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    // Everything but the model file is ready.
    expect(find.text('Ready'), findsNWidgets(4));
    expect(find.text('Missing'), findsOneWidget);
    expect(find.text('2.0 GB free · 416 MB needed'), findsOneWidget);
    expect(find.text('Download model'), findsOneWidget);
  });

  testWidgets('a build without the engine says so but still downloads', (
    WidgetTester tester,
  ) async {
    engine
      ..runtimeState = SpeechRuntimeState.unavailable
      ..permission = SpeechPermissionState.unknown
      ..freeBytesValue = null;
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    await pumpSheet(tester, container);

    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('Unknown'), findsNWidgets(2));
    expect(find.textContaining('no on-device speech engine'), findsOneWidget);
    expect(find.text('Download model'), findsOneWidget);
  });

  testWidgets('downloading shows progress, then the model is installed', (
    WidgetTester tester,
  ) async {
    store.totalBytes = 100 * 1024 * 1024;
    store.chunks = 8;
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    await pumpSheet(tester, container);
    await tester.tap(find.text('Download model'));
    await tester.pump();

    expect(find.text('Cancel download'), findsOneWidget);

    await settle(tester);

    expect(find.text('Remove model'), findsOneWidget);
    expect(find.textContaining('Installed'), findsOneWidget);
    expect(store.installed, isTrue);
  });

  testWidgets('a failed download reports why and offers a resume', (
    WidgetTester tester,
  ) async {
    store
      ..partial = 40 * 1024 * 1024
      ..failure = const NetworkException('The model download failed.');
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    await pumpSheet(tester, container);
    await tester.tap(find.text('Resume download'));
    await settle(tester);

    expect(find.text('The model download failed.'), findsOneWidget);
    expect(find.text('Resume download'), findsOneWidget);
  });
}
