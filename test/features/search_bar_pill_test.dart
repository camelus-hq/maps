import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/data/fakes/fake_social_service.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/features/map_home/widgets/search_bar_pill.dart';
import 'package:openmaps/state/ports.dart';

void main() {
  Future<void> pumpPill(WidgetTester tester, ProviderContainer container) {
    return tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(body: SearchBarPill(onTap: () {})),
        ),
      ),
    );
  }

  testWidgets('the account slot shows the signed-in profile avatar', (
    WidgetTester tester,
  ) async {
    final FakeSocialService social = FakeSocialService();
    addTearDown(social.dispose);
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[socialServiceProvider.overrideWithValue(social)],
    );
    addTearDown(container.dispose);

    await pumpPill(tester, container);
    await tester.pumpAndSettle();

    expect(find.byType(PlayAvatar), findsOneWidget);
    expect(find.byIcon(PlayIcons.user), findsNothing);
  });

  testWidgets('the account slot falls back to a person icon when signed out', (
    WidgetTester tester,
  ) async {
    final FakeSocialService social = FakeSocialService(signedIn: false);
    addTearDown(social.dispose);
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[socialServiceProvider.overrideWithValue(social)],
    );
    addTearDown(container.dispose);

    await pumpPill(tester, container);
    await tester.pumpAndSettle();

    expect(find.byIcon(PlayIcons.user), findsOneWidget);
  });

  testWidgets('the microphone opens the voice assistant', (
    WidgetTester tester,
  ) async {
    final FakeSocialService social = FakeSocialService();
    addTearDown(social.dispose);
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[socialServiceProvider.overrideWithValue(social)],
    );
    addTearDown(container.dispose);
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) =>
              Scaffold(body: SearchBarPill(onTap: () {})),
        ),
        GoRoute(
          path: '/assistant',
          builder: (BuildContext context, GoRouterState state) =>
              const Scaffold(body: Text('ASSISTANT')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(PlayIcons.microphone));
    await tester.pumpAndSettle();

    expect(find.text('ASSISTANT'), findsOneWidget);
  });
}
