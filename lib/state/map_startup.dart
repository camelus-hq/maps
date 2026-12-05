import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/camera.dart';
import '../domain/entities/lat_lon.dart';
import '../domain/entities/location_sample.dart';
import '../domain/ports/location_service.dart';
import 'follow.dart';
import 'location.dart';
import 'navigation.dart';
import 'route.dart';

/// The camera the map falls back to when the device cannot be located (the
/// location permission is denied, or the OS location service is off): Germany,
/// zoomed out to the whole country rather than a single city.
///
/// This is also the map's initial camera, so a run without permission opens
/// here with no intermediate city flash.
const Camera germanyCamera = Camera(
  target: LatLon(51.1657, 10.4515),
  zoom: 5.6,
);

/// The camera the map should open on, given what the OS already knows.
///
/// When [service] can read a cached fix and permission is already granted, the
/// map opens **on the device** at the follow zoom — no Germany flash, and no
/// permission prompt (see [CachedLocationService]). Otherwise it opens on
/// [germanyCamera]. Bounded so a slow platform call can never stall startup.
Future<Camera> resolveOpeningCamera(LocationService service) async {
  if (service case final CachedLocationService cachedService) {
    try {
      final LocationSample? cached = await cachedService
          .cachedPosition()
          .timeout(const Duration(seconds: 2));
      if (cached != null) {
        return Camera(
          target: cached.position,
          zoom: FollowController.locationZoom,
        );
      }
    } catch (_) {
      // Fall through to the country fallback.
    }
  }
  return germanyCamera;
}

/// Chooses the map's opening camera once the map home is first shown.
///
/// The default is to lock onto the device: as soon as the location tracker
/// reports we can be located — a fix, or permission granted with the service on
/// — follow is enabled, so the map opens on the user. The fallback when we
/// cannot be located is the *initial* camera ([resolveOpeningCamera] →
/// [germanyCamera]), so this routine never moves the camera itself: it only
/// locks on. Deciding "cannot locate" once, it does not later take over a camera
/// the user has moved; the locate button is the way back.
///
/// Watched once by the map-home screen and applies at most once per session.
class MapStartupController extends Notifier<bool> {
  ProviderSubscription<LocationState>? _locationSub;
  bool _decided = false;

  @override
  bool build() {
    _locationSub = ref.listen<LocationState>(
      locationTrackerProvider,
      (_, LocationState next) => _decide(next),
    );
    ref.onDispose(() {
      _locationSub?.close();
      _locationSub = null;
    });
    // The tracker may already hold a fix (and its state is not readable during
    // this build), so check once the notifier is safe to update.
    scheduleMicrotask(() {
      if (ref.mounted) {
        _decide(ref.read(locationTrackerProvider));
      }
    });
    return false;
  }

  void _decide(LocationState location) {
    if (_decided) {
      return;
    }
    // Directions or an active guidance session own the camera on a cold start
    // (e.g. a deep link straight into a route): never take it over from here.
    if (ref.read(routeControllerProvider).status != RouteStatus.idle ||
        ref.read(navigationControllerProvider).status != NavStatus.idle) {
      _decided = true;
      _closeLocationSub();
      return;
    }
    if (location.hasFix || location.available == true) {
      _decided = true;
      _closeLocationSub();
      state = true;
      unawaited(ref.read(followModeProvider.notifier).enable());
      return;
    }
    if (location.available == false) {
      // Cannot locate: keep the initial camera (Germany, or the OS's cached fix
      // when permission exists but the service is off). Do not follow.
      _decided = true;
      _closeLocationSub();
    }
  }

  void _closeLocationSub() {
    _locationSub?.close();
    _locationSub = null;
  }
}

final NotifierProvider<MapStartupController, bool> mapStartupProvider =
    NotifierProvider<MapStartupController, bool>(MapStartupController.new);
