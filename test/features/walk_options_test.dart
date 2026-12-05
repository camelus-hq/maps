import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/domain/entities/walking_options.dart';
import 'package:openmaps/features/design/play_icons.dart';
import 'package:openmaps/features/directions/screens/directions_sheet.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/route.dart';

void main() {
  Future<ProviderContainer> planWalkRoute() async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final registry = container.read(commandRegistryProvider);
    final List<Object?> results = await registry.dispatch(
      'search.query',
      <String, Object?>{'text': 'coffee'},
    ) as List<Object?>;
    final String id = (results.first as Map<String, Object?>)['id']! as String;
    await registry.dispatch('route.plan', <String, Object?>{'id': id});
    await registry.dispatch('route.mode', <String, Object?>{'mode': 'walk'});
    return container;
  }

  Future<void> pumpSheet(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: DirectionsSheet())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the walk mode shows the pedestrian options', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await planWalkRoute();
    await pumpSheet(tester, container);

    expect(find.text('Walking'), findsOneWidget);
    expect(find.text('Pedestrian Type'), findsOneWidget);
    expect(find.text('Use Hills'), findsOneWidget);
    expect(find.text('Use Lit Streets'), findsOneWidget);
    expect(find.text('Walking Speed'), findsOneWidget);
    expect(find.text('Maximum Hiking Difficulty'), findsOneWidget);
    // The live hints carry the units from the reference panel.
    expect(find.text('5.1 km/h'), findsOneWidget);
    expect(find.text('5 difficulty'), findsOneWidget);
    expect(find.text('0.5 willingness'), findsOneWidget);
    expect(find.text('0 willingness'), findsOneWidget);
  });

  testWidgets('picking a pedestrian type stores it and follows its speed', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await planWalkRoute();
    await pumpSheet(tester, container);

    await tester.ensureVisible(find.text('Foot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Foot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wheelchair').last);
    await tester.pumpAndSettle();

    final WalkingOptions walking = container
        .read(routeControllerProvider)
        .walking;
    expect(walking.pedestrianType, PedestrianType.wheelchair);
    // A wheelchair's default walking speed is 4 km/h.
    expect(walking.effectiveWalkingSpeed, 4);
  });

  testWidgets('a setting tooltip explains it on long press', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await planWalkRoute();
    await pumpSheet(tester, container);

    await tester.ensureVisible(find.byIcon(PlayIcons.help).first);
    await tester.pumpAndSettle();
    await tester.longPress(find.byIcon(PlayIcons.help).first);
    await tester.pump();

    // The first control is Walking Speed.
    expect(find.textContaining('Sets the ETA'), findsOneWidget);
  });

  testWidgets('the walk options are hidden for other travel modes', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await planWalkRoute();
    await pumpSheet(tester, container);
    expect(find.text('Walking'), findsOneWidget);

    await tester.tap(find.text('Drive'));
    await tester.pumpAndSettle();

    expect(find.text('Walking'), findsNothing);
  });

  testWidgets('reset restores the app defaults', (WidgetTester tester) async {
    final ProviderContainer container = await planWalkRoute();
    final registry = container.read(commandRegistryProvider);
    await registry.dispatch('route.walk', <String, Object?>{
      'pedestrian_type': 'wheelchair',
      'use_lit': 1,
      'max_hiking_difficulty': 2,
    });
    await pumpSheet(tester, container);

    await tester.ensureVisible(find.text('Reset to defaults'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset to defaults'));
    await tester.pumpAndSettle();

    expect(
      container.read(routeControllerProvider).walking,
      WalkingOptions.defaults,
    );
  });
}
