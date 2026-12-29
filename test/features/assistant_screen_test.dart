import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/data/fakes/fake_assistant_service.dart';
import 'package:openmaps/data/fakes/fake_assistant_tools.dart';
import 'package:openmaps/data/fakes/fake_speech_to_text_service.dart';
import 'package:openmaps/domain/entities/ai_provider.dart';
import 'package:openmaps/features/assistant/screens/assistant_screen.dart';
import 'package:openmaps/features/assistant/widgets/assistant_edge_glow.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/state/assistant.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/settings.dart';

/// The assistant plane: it renders the explicit state and dispatches into the
/// controller — never holding state of its own.
void main() {
  ProviderContainer buildContainer() {
    return ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(FakeAssistantService()),
        assistantToolsProvider.overrideWithValue(FakeAssistantTools()),
      ],
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: AssistantScreen()),
      ),
    );
    // The first frame, then the post-frame beginSession() callback.
    await tester.pump();
    await tester.pump();
  }

  /// The edge glow animates forever, so `pumpAndSettle` would never return;
  /// pump a bounded number of frames to let the async turn resolve instead.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> configureProvider(ProviderContainer container) => container
      .read(settingsProvider.notifier)
      .setAiProvider(
        const AiProviderConfig(
          baseUrl: 'https://api.example.com/v1',
          model: 'test-model',
        ),
      );

  testWidgets('opens listening and glows with the listening phase', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = buildContainer();
    addTearDown(container.dispose);

    await pumpScreen(tester, container);

    expect(
      container.read(assistantControllerProvider).phase,
      AssistantPhase.listening,
    );
    final AssistantEdgeGlow glow = tester.widget<AssistantEdgeGlow>(
      find.byType(AssistantEdgeGlow),
    );
    expect(glow.phase, AssistantPhase.listening);
    // Voice input is unavailable in the keyless build, so the control offers the
    // microphone (to retry) rather than a stop button for a mic that is not on.
    expect(find.byIcon(PlayIcons.microphone), findsOneWidget);
    expect(find.byIcon(PlayIcons.stop), findsNothing);
  });

  testWidgets('shows a stop control when the recogniser is available', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(FakeAssistantService()),
        assistantToolsProvider.overrideWithValue(FakeAssistantTools()),
        speechToTextProvider.overrideWithValue(
          FakeSpeechToTextService(available: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await pumpScreen(tester, container);
    await settle(tester);

    expect(find.byIcon(PlayIcons.stop), findsOneWidget);
    expect(find.byIcon(PlayIcons.microphone), findsNothing);
  });

  testWidgets('typing a request streams the reply', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = buildContainer();
    addTearDown(container.dispose);
    await configureProvider(container);

    await pumpScreen(tester, container);

    await tester.enterText(find.byType(EditableText), 'hello');
    await tester.tap(find.byIcon(PlayIcons.send));
    await settle(tester);

    expect(find.text('Echo: hello'), findsOneWidget);
    expect(
      container.read(assistantControllerProvider).phase,
      AssistantPhase.listening,
    );
  });

  testWidgets('without a provider it offers the settings shortcut', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = buildContainer();
    addTearDown(container.dispose);

    await pumpScreen(tester, container);

    await tester.enterText(find.byType(EditableText), 'hello');
    await tester.tap(find.byIcon(PlayIcons.send));
    await settle(tester);

    expect(
      find.text(
        'Add an inference provider in Settings to use the voice assistant.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('says voice input is unavailable and invites typing', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = buildContainer();
    addTearDown(container.dispose);

    await pumpScreen(tester, container);
    await settle(tester);

    expect(
      find.text('Voice input is not available here — type instead.'),
      findsOneWidget,
    );
  });

  testWidgets('offers the voice-model setup when the recogniser is missing', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = buildContainer();
    addTearDown(container.dispose);

    await pumpScreen(tester, container);
    await settle(tester);

    await tester.tap(find.text('Set up voice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);

    expect(find.text('Offline voice model'), findsOneWidget);
    expect(find.text('Speech engine'), findsOneWidget);
  });

  testWidgets('the close button ends the session', (WidgetTester tester) async {
    final ProviderContainer container = buildContainer();
    addTearDown(container.dispose);

    await pumpScreen(tester, container);
    await tester.tap(find.byIcon(PlayIcons.close));
    await tester.pump();

    expect(
      container.read(assistantControllerProvider).phase,
      AssistantPhase.closed,
    );
  });

  testWidgets('the composer is disabled while a turn is in flight', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(
          FakeAssistantService(delay: const Duration(milliseconds: 40)),
        ),
        assistantToolsProvider.overrideWithValue(FakeAssistantTools()),
      ],
    );
    addTearDown(container.dispose);
    await configureProvider(container);

    await pumpScreen(tester, container);
    await tester.enterText(find.byType(EditableText), 'hello');
    await tester.tap(find.byIcon(PlayIcons.send));
    await tester.pump();

    expect(container.read(assistantControllerProvider).isBusy, isTrue);
    // While busy the mic is replaced by a spinner.
    expect(find.byType(PlaySpinner), findsOneWidget);

    await settle(tester);
    expect(container.read(assistantControllerProvider).isBusy, isFalse);
  });
}
