import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openmaps/app/app.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/data/fakes/fake_app_installer.dart';
import 'package:openmaps/data/fakes/fake_app_version_source.dart';
import 'package:openmaps/data/fakes/fake_release_source.dart';
import 'package:openmaps/data/fakes/fake_social_service.dart';
import 'package:openmaps/domain/entities/app_settings.dart';
import 'package:openmaps/domain/entities/app_update.dart';
import 'package:openmaps/domain/entities/push.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/features/settings/screens/settings_screen.dart';
import 'package:openmaps/l10n/l10n.dart';
import 'package:openmaps/state/control_status.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/settings.dart';
import 'package:openmaps/state/update.dart';

final Uri _apkUrl = Uri.parse('https://example.com/app/app.apk');

void main() {
  testWidgets('the theme setting switches the play palette too', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const OpenMapsApp(),
      ),
    );
    await tester.pumpAndSettle();

    PlayTheme playTheme = tester.widget<PlayTheme>(find.byType(PlayTheme));
    expect(playTheme.colors.brightness, Brightness.light);

    await container.read(settingsProvider.notifier).setTheme(AppThemeMode.dark);
    await tester.pumpAndSettle();

    playTheme = tester.widget<PlayTheme>(find.byType(PlayTheme));
    expect(playTheme.colors.brightness, Brightness.dark);
    expect(identical(playTheme.colors, PlayColors.dark), isTrue);
  });

  testWidgets('settings screen changes units and theme', (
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

    await tester.tap(find.text('Imperial'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).unit, DistanceUnit.imperial);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).theme, AppThemeMode.dark);
  });

  testWidgets('shows the signed-in account and signs out', (
    WidgetTester tester,
  ) async {
    final FakeSocialService social = FakeSocialService();
    addTearDown(social.dispose);
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[socialServiceProvider.overrideWithValue(social)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // The signed-in identity is shown with a way out.
    expect(find.text('Friend 1111'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(social.isLoggedIn, isFalse);
    expect(find.text('Not signed in'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
  });

  testWidgets('the developer option toggles listing every OSM tag', (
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
    expect(container.read(settingsProvider).showOsmTags, isFalse);

    final Finder toggle = find.text('Show all OpenStreetMap tags');
    await tester.scrollUntilVisible(toggle, 200);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).showOsmTags, isTrue);
  });

  testWidgets('the control server setting toggles and explains connecting', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        localNetworkAddressProvider.overrideWith(
          (Ref ref) async => '192.168.1.42',
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).controlServerEnabled, isFalse);

    final Finder toggle = find.text('Control server (MCP)');
    await tester.scrollUntilVisible(toggle, 200);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).controlServerEnabled, isTrue);
    // Enabling mints the shared token.
    expect(container.read(settingsProvider).controlServerToken, isNotEmpty);

    final Finder connect = find.text('Connection details');
    await tester.scrollUntilVisible(connect, 200);
    await tester.pumpAndSettle();
    await tester.tap(connect);
    await tester.pumpAndSettle();

    // The sheet shows the device address and the connection steps.
    expect(find.text('Device address'), findsOneWidget);
    expect(find.text('192.168.1.42'), findsWidgets);
    expect(find.text('MCP endpoint'), findsOneWidget);
    expect(
      find.textContaining('adb forward tcp:7981 tcp:7981'),
      findsOneWidget,
    );

    // The copy button puts the MCP client config on the clipboard.
    final List<MethodCall> clipboard = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            clipboard.add(call);
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.tap(find.text('Copy').first);
    await tester.pumpAndSettle();

    expect(clipboard, isNotEmpty);
    final Map<Object?, Object?> data =
        clipboard.single.arguments as Map<Object?, Object?>;
    expect(data['text'], contains('http://192.168.1.42:7982/mcp'));
  });

  testWidgets('the search provider setting switches to OpenStreetMap', (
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
    expect(
      container.read(settingsProvider).searchBackend,
      SearchBackend.mapbox,
    );

    final Finder choice = find.text('OpenStreetMap');
    await tester.scrollUntilVisible(choice, 200);
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pumpAndSettle();

    expect(
      container.read(settingsProvider).searchBackend,
      SearchBackend.openstreetmap,
    );
  });

  testWidgets('the Camelus option is offered and selects the service set', (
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

    final Finder choice = find.text('Camelus');
    await tester.scrollUntilVisible(choice, 200);
    await tester.pumpAndSettle();
    await tester.tap(choice);
    await tester.pumpAndSettle();

    expect(
      container.read(settingsProvider).searchBackend,
      SearchBackend.camelus,
    );
  });

  testWidgets('shows the installed version from the platform metadata', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        appVersionSourceProvider.overrideWithValue(
          FakeAppVersionSource(
            version: const AppVersion(versionCode: 1234, versionName: '2.3.4'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final Finder row = find.text('Installed version');
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    expect(find.text('2.3.4 (1234)'), findsOneWidget);
  });

  testWidgets('offers an available update and installs it', (
    WidgetTester tester,
  ) async {
    final AppRelease release = AppRelease(
      versionCode: 2002,
      versionName: '1.4.0',
      apkUrl: _apkUrl,
    );
    final FakeAppInstaller installer = FakeAppInstaller();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        appVersionSourceProvider.overrideWithValue(
          FakeAppVersionSource(
            version: const AppVersion(versionCode: 2001, versionName: '1.3.0'),
          ),
        ),
        releaseSourceProvider.overrideWithValue(
          FakeReleaseSource(release: release),
        ),
        appInstallerProvider.overrideWithValue(installer),
      ],
    );
    addTearDown(container.dispose);
    await container.read(updateControllerProvider.notifier).check();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final Finder row = find.text('Update available — 1.4.0');
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(installer.installs, <AppRelease>[release]);
  });

  testWidgets('still offers the update after the prompt was declined', (
    WidgetTester tester,
  ) async {
    final AppRelease release = AppRelease(
      versionCode: 2002,
      versionName: '1.4.0',
      apkUrl: _apkUrl,
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        appVersionSourceProvider.overrideWithValue(
          FakeAppVersionSource(
            version: const AppVersion(versionCode: 2001, versionName: '1.3.0'),
          ),
        ),
        releaseSourceProvider.overrideWithValue(
          FakeReleaseSource(release: release),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(updateControllerProvider.notifier).check();
    await container.read(updateControllerProvider.notifier).dismissPrompt();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final Finder row = find.text('Update available — 1.4.0');
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
  });

  testWidgets('surfaces an install failure on the update row', (
    WidgetTester tester,
  ) async {
    final AppRelease release = AppRelease(
      versionCode: 2002,
      versionName: '1.4.0',
      apkUrl: _apkUrl,
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        appVersionSourceProvider.overrideWithValue(
          FakeAppVersionSource(
            version: const AppVersion(versionCode: 2001, versionName: '1.3.0'),
          ),
        ),
        releaseSourceProvider.overrideWithValue(
          FakeReleaseSource(release: release),
        ),
        appInstallerProvider.overrideWithValue(
          FakeAppInstaller(failure: const UnsupportedException('No installer')),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(updateControllerProvider.notifier).check();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final Finder row = find.text('Update available — 1.4.0');
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    expect(find.text('No installer'), findsOneWidget);
  });

  testWidgets('summarises the changelog on the update row', (
    WidgetTester tester,
  ) async {
    final AppRelease release = AppRelease(
      versionCode: 2002,
      versionName: '1.4.0',
      apkUrl: _apkUrl,
      releaseNotes: '- first change\n- second change\n- third change',
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        appVersionSourceProvider.overrideWithValue(
          FakeAppVersionSource(
            version: const AppVersion(versionCode: 2001, versionName: '1.3.0'),
          ),
        ),
        releaseSourceProvider.overrideWithValue(
          FakeReleaseSource(release: release),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(updateControllerProvider.notifier).check();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final Finder row = find.text('Update available — 1.4.0');
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    expect(find.textContaining('first change'), findsOneWidget);
    expect(find.textContaining('+2 more'), findsOneWidget);
  });

  testWidgets('the notifications setting offers Firebase and Off only', (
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

    expect(
      container.read(settingsProvider).pushTransport,
      PushTransport.firebase,
    );

    await tester.scrollUntilVisible(find.text('Firebase'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Firebase'), findsOneWidget);
    expect(find.text('UnifiedPush'), findsNothing);

    await tester.tap(find.text('Off').first);
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).pushTransport, PushTransport.off);
  });

  testWidgets('the trips-to-keep control can turn recording off', (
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
    expect(container.read(settingsProvider).tripRecordingEnabled, isTrue);

    // The "Off" inside the recent-trips segmented control (not the push one).
    // Scroll it into view first: the ListView builds lazily, so the control
    // does not exist until its section is near the viewport.
    await tester.scrollUntilVisible(find.text('Trips to keep'), 300);
    await tester.pumpAndSettle();

    final Finder off = find.descendant(
      of: find.byType(PlaySegmented<int>),
      matching: find.text('Off'),
    );
    await tester.ensureVisible(off);
    await tester.pumpAndSettle();
    await tester.tap(off);
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).recentTripsLimit, 0);
    expect(container.read(settingsProvider).tripRecordingEnabled, isFalse);
  });

  testWidgets('the language setting switches the whole app language', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? child) {
            return MaterialApp(
              locale: ref.watch(appLocaleProvider),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SettingsScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    // Choose German from the Language section.
    final Finder german = find.text('German');
    await tester.scrollUntilVisible(german, 200);
    await tester.pumpAndSettle();
    await tester.tap(german);
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).language, AppLanguage.german);
    // The app is now German: the settings title and the rows follow.
    expect(find.text('Einstellungen'), findsOneWidget);
    expect(find.text('Deutsch'), findsOneWidget);
    expect(find.text('German'), findsNothing);
  });
}
