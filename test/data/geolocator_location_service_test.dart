import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_device_compass/flutter_device_compass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:openmaps/data/location/geolocator_location_service.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/location_sample.dart';

/// A geolocator [Position] with only the fields the adapter reads.
Position _position({double lat = 48.1, double lon = 11.6}) => Position(
  latitude: lat,
  longitude: lon,
  timestamp: DateTime.utc(2026),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

/// Guards the stream lifecycle: toggling follow/navigation must never leave the
/// underlying geolocator or compass subscriptions running (a leak that grows
/// with every toggle).
///
/// The source streams are broadcast controllers so `close()` in teardown
/// completes even when they were never listened to.
void main() {
  test(
    'cancelling the position stream releases the underlying subscriptions',
    () async {
      final StreamController<Position> positions =
          StreamController<Position>.broadcast();
      final StreamController<CompassEvent> compass =
          StreamController<CompassEvent>.broadcast();
      addTearDown(positions.close);
      addTearDown(compass.close);

      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionCheck: () async => true,
        positionEvents: () => positions.stream,
        compassEvents: compass.stream,
      );

      final StreamSubscription<Object?> subscription = service
          .positionStream()
          .listen((_) {});
      await pumpEventQueue();
      expect(positions.hasListener, isTrue);
      expect(compass.hasListener, isTrue);

      await subscription.cancel();
      await pumpEventQueue();
      expect(positions.hasListener, isFalse);
      expect(compass.hasListener, isFalse);
    },
  );

  test(
    'cancelling before the permission check resolves does not leak',
    () async {
      final StreamController<Position> positions =
          StreamController<Position>.broadcast();
      final StreamController<CompassEvent> compass =
          StreamController<CompassEvent>.broadcast();
      final Completer<bool> permission = Completer<bool>();
      addTearDown(positions.close);
      addTearDown(compass.close);

      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionCheck: () => permission.future,
        positionEvents: () => positions.stream,
        compassEvents: compass.stream,
      );

      final StreamSubscription<Object?> subscription = service
          .positionStream()
          .listen((_) {});
      await subscription.cancel(); // cancel while the check is still pending
      permission.complete(true); // the async start now resumes
      await pumpEventQueue();

      expect(positions.hasListener, isFalse);
      expect(compass.hasListener, isFalse);
    },
  );

  test('availability follows the OS service status and permission', () async {
    final StreamController<ServiceStatus> statuses =
        StreamController<ServiceStatus>.broadcast();
    addTearDown(statuses.close);

    final GeolocatorLocationService service = GeolocatorLocationService(
      permissionCheck: () async => true,
      serviceStatusEvents: () => statuses.stream,
    );

    final List<bool> seen = <bool>[];
    final StreamSubscription<bool> subscription = service
        .availabilityStream()
        .listen(seen.add);
    await pumpEventQueue();
    // Permission granted and services assumed on → available.
    expect(seen, <bool>[true]);

    statuses.add(ServiceStatus.disabled);
    await pumpEventQueue();
    expect(seen.last, isFalse);

    statuses.add(ServiceStatus.enabled);
    await pumpEventQueue();
    expect(seen.last, isTrue);

    await subscription.cancel();
  });

  test('availability is false when permission is not granted', () async {
    final GeolocatorLocationService service = GeolocatorLocationService(
      permissionCheck: () async => false,
      serviceStatusEvents: () => const Stream<ServiceStatus>.empty(),
    );

    final List<bool> seen = <bool>[];
    final StreamSubscription<bool> subscription = service
        .availabilityStream()
        .listen(seen.add);
    await pumpEventQueue();
    expect(seen, <bool>[false]);

    await subscription.cancel();
  });

  test(
    'cancelling availability releases the service status subscription',
    () async {
      final StreamController<ServiceStatus> statuses =
          StreamController<ServiceStatus>.broadcast();
      addTearDown(statuses.close);

      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionCheck: () async => true,
        serviceStatusEvents: () => statuses.stream,
      );

      final StreamSubscription<bool> subscription = service
          .availabilityStream()
          .listen((_) {});
      await pumpEventQueue();
      expect(statuses.hasListener, isTrue);

      await subscription.cancel();
      await pumpEventQueue();
      expect(statuses.hasListener, isFalse);
    },
  );

  test('concurrent callers share one permission request', () async {
    int calls = 0;
    final StreamController<Position> positions =
        StreamController<Position>.broadcast();
    final StreamController<ServiceStatus> statuses =
        StreamController<ServiceStatus>.broadcast();
    addTearDown(positions.close);
    addTearDown(statuses.close);

    final GeolocatorLocationService service = GeolocatorLocationService(
      permissionCheck: () async {
        calls++;
        await Future<void>.delayed(Duration.zero);
        return true;
      },
      positionEvents: () => positions.stream,
      compassEvents: const Stream<CompassEvent>.empty(),
      serviceStatusEvents: () => statuses.stream,
    );

    // Both streams start at once, as they do on the map home mount.
    final StreamSubscription<Object?> positionSub = service
        .positionStream()
        .listen((_) {});
    final StreamSubscription<Object?> availabilitySub = service
        .availabilityStream()
        .listen((_) {});
    await pumpEventQueue();
    expect(calls, 1);

    await positionSub.cancel();
    await availabilitySub.cancel();
  });

  group('cachedPosition', () {
    test('never reads the cache without permission', () async {
      int reads = 0;
      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionStatus: () async => LocationPermission.denied,
        lastKnownPosition: () async {
          reads++;
          return _position();
        },
      );

      expect(await service.cachedPosition(), isNull);
      expect(reads, 0, reason: 'the cache must not be read without permission');
    });

    test('returns the OS cached fix when permission is granted', () async {
      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionStatus: () async => LocationPermission.whileInUse,
        lastKnownPosition: () async => _position(),
      );

      final LocationSample? sample = await service.cachedPosition();
      expect(sample, isNotNull);
      expect(sample!.position, const LatLon(48.1, 11.6));
    });

    test('a missing cache reads as no position', () async {
      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionStatus: () async => LocationPermission.always,
        lastKnownPosition: () async => null,
      );

      expect(await service.cachedPosition(), isNull);
    });

    test('a platform error degrades to no position', () async {
      final GeolocatorLocationService service = GeolocatorLocationService(
        permissionStatus: () async => LocationPermission.always,
        lastKnownPosition: () async => throw StateError('no cache'),
      );

      expect(await service.cachedPosition(), isNull);
    });
  });

  group('buildLocationSettings', () {
    test('iOS uses AppleSettings with background updates enabled', () {
      final LocationSettings settings =
          GeolocatorLocationService.buildLocationSettings(
            platform: TargetPlatform.iOS,
          );
      expect(settings, isA<AppleSettings>());
      final AppleSettings apple = settings as AppleSettings;
      expect(apple.accuracy, LocationAccuracy.bestForNavigation);
      expect(apple.distanceFilter, 0);
      expect(apple.allowBackgroundLocationUpdates, isTrue);
      expect(apple.pauseLocationUpdatesAutomatically, isFalse);
    });

    test('Android uses AndroidSettings with a 1 Hz interval', () {
      final LocationSettings settings =
          GeolocatorLocationService.buildLocationSettings(
            platform: TargetPlatform.android,
          );
      expect(settings, isA<AndroidSettings>());
      final AndroidSettings android = settings as AndroidSettings;
      expect(android.accuracy, LocationAccuracy.bestForNavigation);
      expect(android.distanceFilter, 0);
      expect(android.intervalDuration, const Duration(seconds: 1));
    });

    test('the web never selects the iOS-only AppleSettings', () {
      final LocationSettings settings =
          GeolocatorLocationService.buildLocationSettings(
            platform: TargetPlatform.iOS,
            isWeb: true,
          );
      expect(settings, isA<AndroidSettings>());
    });
  });
}
