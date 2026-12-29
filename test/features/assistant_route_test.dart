import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/app/app.dart';
import 'package:openmaps/data/fakes/fake_assistant_service.dart';
import 'package:openmaps/data/fakes/fake_assistant_tools.dart';
import 'package:openmaps/features/assistant/screens/assistant_screen.dart';
import 'package:openmaps/state/assistant.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/ports.dart';

/// `ai.open`/`ai.close` drive the real router (as an agent would), which is
/// where a route-context mistake bites: the commands must never read the router
/// state from a context that is not under a route builder.
void main() {
  testWidgets('ai.open and ai.close show and dismiss the plane', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(FakeAssistantService()),
        assistantToolsProvider.overrideWithValue(FakeAssistantTools()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AssistantScreen), findsNothing);

    // The plane animates forever, so pump fixed frames rather than settling.
    await container
        .read(commandRegistryProvider)
        .dispatch('ai.open', const <String, Object?>{});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(
      container.read(assistantControllerProvider).phase,
      AssistantPhase.listening,
    );

    // Closing must reach the router without throwing.
    await container
        .read(commandRegistryProvider)
        .dispatch('ai.close', const <String, Object?>{});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AssistantScreen), findsNothing);
    expect(
      container.read(assistantControllerProvider).phase,
      AssistantPhase.closed,
    );
  });
}
