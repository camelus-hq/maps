import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/domain/entities/ai_provider.dart';
import 'package:openmaps/features/settings/screens/settings_screen.dart';
import 'package:openmaps/state/settings.dart';

/// The "add an inference provider" flow: the user enters any OpenAI-compatible
/// URL + model + key, and nothing about the provider is hardcoded.
void main() {
  testWidgets('configures an OpenAI-compatible provider from settings', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).aiProvider.isConfigured, isFalse);

    final Finder row = find.text('Inference provider');
    await tester.scrollUntilVisible(row, 300);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    // Base URL, model, API key, system prompt — in that order.
    final Finder fields = find.byType(EditableText);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'https://api.example.com/v1');
    await tester.enterText(fields.at(1), 'gpt-4o-mini');
    await tester.enterText(fields.at(2), 'sk-test-key');

    await tester.tap(find.text('Save'));
    // Let the sheet close and the confirmation toast run its course so no timer
    // outlives the test.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));

    final AiProviderConfig provider = container
        .read(settingsProvider)
        .aiProvider;
    expect(provider.baseUrl, 'https://api.example.com/v1');
    expect(provider.model, 'gpt-4o-mini');
    expect(provider.apiKey, 'sk-test-key');
    expect(provider.isConfigured, isTrue);

    // The row now summarises the provider (model · host), never the key.
    final Finder summary = find.text('Inference provider');
    await tester.scrollUntilVisible(summary, 300);
    await tester.pump();
    expect(find.text('gpt-4o-mini · api.example.com'), findsOneWidget);
  });
}
