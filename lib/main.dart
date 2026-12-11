// Copyright (C) 2026 1-leo

// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.

// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.

// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:ndk/ndk.dart';
import 'package:ndk_flutter/ndk_flutter.dart';

import 'app/app.dart';
import 'app/database_bootstrap.dart';
import 'app/di.dart';
import 'app/push_bootstrap.dart';
import 'control/control_args.dart';
import 'control/control_server.dart';
import 'control/mcp/screenshot_source.dart';
import 'core/config/app_config.dart';
import 'data/location/geolocator_location_service.dart';
import 'data/nostr/nostr_bootstrap.dart';
import 'domain/entities/app_settings.dart';
import 'domain/entities/camera.dart';
import 'domain/ports/app_database.dart';
import 'domain/ports/location_service.dart';
import 'state/commands/commands_provider.dart';
import 'state/map_startup.dart';
import 'state/ports.dart';
import 'state/screenshot.dart';
import 'state/settings.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppConfig config = AppConfig.fromEnvironment();

  // One Nostr client for the whole app; accounts are restored from secure
  // storage before the first frame so a signed-in user starts signed in.
  final Ndk ndk = NostrBootstrap.createClient();
  final NdkFlutter ndkFlutter = NostrBootstrap.wrap(ndk);
  try {
    await ndkFlutter.restoreAccountsState();
  } catch (error) {
    debugPrint('Could not restore the Nostr session: $error');
  }

  // The local database (metrics + most settings). Opened before the first frame
  // so its migrations run once at startup; a failure falls back to an in-memory
  // store rather than blocking the app.
  final AppDatabase database = await openAppDatabaseSafely();

  // The map opens on the device when it may already be located: read the OS's
  // cached fix (no permission prompt) and use it as the opening camera, so a
  // permitted start lands on the user instead of flashing the country fallback.
  // The one GNSS adapter instance is shared with the provider scope below.
  final LocationService locationService = GeolocatorLocationService();
  final Camera initialCamera = await resolveOpeningCamera(locationService);

  final ProviderContainer container = ProviderContainer(
    overrides: buildAppOverrides(
      config,
      ndk: ndk,
      ndkFlutter: ndkFlutter,
      database: database,
      locationService: locationService,
      initialCamera: initialCamera,
    ),
  );

  if (kIsWeb) {
    usePathUrlStrategy();
  }
  GoRouter.optionURLReflectsImperativeAPIs = true;

  // Development key from `--dart-define=NOSTR_NSEC=…` (never committed): sign
  // in without the login screen. A restored account always wins, and the key is
  // ignored (and compiled out, see AppConfig.fromEnvironment) in a release
  // build so a production APK never auto-signs-in.
  if (!kReleaseMode &&
      config.hasNostrKey &&
      !container.read(socialServiceProvider).isLoggedIn) {
    try {
      await container
          .read(socialServiceProvider)
          .signInWithPrivateKey(config.nostrNsec);
    } catch (error) {
      debugPrint('Could not sign in with the configured Nostr key: $error');
    }
  }

  // Push: install the FCM background handler (a no-op without a backend). The
  // registration itself is driven by `pushStatusProvider`.
  installPushBackgroundHandler(config);

  // The control channel (JSON lines + the MCP bridge) is opt-in. The "Control
  // server" setting turns it on in any build — including a release — and
  // `--control <port>` is a debug/profile-only override for development runs.
  // It is off by default and only started while enabled, so the app binds no
  // socket and stays lightweight otherwise. A release build listens on every
  // interface (0.0.0.0) so an agents host on the LAN can reach the phone; a
  // debug/profile build stays on loopback (see `docs/mcp.md`).
  final ControlArgs controlArgs = ControlArgs.parse(args);
  final int controlPort = controlArgs.port ?? defaultControlPort;
  final bool flagForcesControl = !kReleaseMode && controlArgs.port != null;
  // The in-app MCP endpoint's screenshot uses the app capture (which composites
  // the live map), so a remote agent gets a real image without adb.
  final ScreenshotSource controlScreenshot = CallbackScreenshotSource(
    () => container.read(screenshotCaptureProvider)(),
  );
  final ControlChannel controlChannel = ControlChannel(
    registry: container.read(commandRegistryProvider),
    port: controlPort,
    address: controlBindAddress(productBuild: kReleaseMode),
    screenshot: controlScreenshot,
  );
  container.listen<AppSettings>(settingsProvider, (
    AppSettings? previous,
    AppSettings next,
  ) {
    final bool enabled = flagForcesControl || next.controlServerEnabled;
    // A release build always requires the token (it is reachable on the LAN); a
    // debug/profile run enabled by the `--control` flag stays token-free.
    final String token = kReleaseMode ? next.controlServerToken : '';
    unawaited(
      controlChannel.setEnabled(enabled, token: token).catchError((
        Object error,
      ) {
        debugPrint(
          'Control channel failed to start on port $controlPort: $error',
        );
      }),
    );
  }, fireImmediately: true);

  runApp(
    UncontrolledProviderScope(container: container, child: const OpenMapsApp()),
  );
}
