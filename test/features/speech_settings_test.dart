import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/data/fakes/fake_speech_engine.dart';
import 'package:openmaps/data/fakes/fake_speech_model_store.dart';
import 'package:openmaps/domain/entities/speech_model.dart';
import 'package:openmaps/features/settings/screens/settings_screen.dart';
import 'package:openmaps/state/ports.dart';

/// The Settings half of the voice-model setup: the row reports the model's state
/// and opens the sheet that fixes it.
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

  Future<Finder> openSettings(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final Finder row = find.text('Voice model');
    await tester.scrollUntilVisible(row, 300);
    await tester.pumpAndSettle();
    return row;
  }

  testWidgets('the row reports the model size and opens the setup sheet', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    final Finder row = await openSettings(tester, container);
    expect(find.text('Not installed · 347 MB'), findsOneWidget);

    await tester.tap(row);
    await tester.pumpAndSettle();

    // The setup sheet, with its preflight checks.
    expect(find.text('Offline voice model'), findsOneWidget);
    expect(find.text('Fluid Speech Mini · 347 MB'), findsOneWidget);
    expect(find.text('Speech engine'), findsOneWidget);
    expect(find.text('Model file'), findsOneWidget);
    expect(find.text('Download model'), findsOneWidget);
  });

  testWidgets('an installed model is reported as installed', (
    WidgetTester tester,
  ) async {
    store.installed = true;
    final ProviderContainer container = build();
    addTearDown(container.dispose);

    await openSettings(tester, container);

    expect(find.text('Installed · Fluid Speech Mini'), findsOneWidget);
  });
}
