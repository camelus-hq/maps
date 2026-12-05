import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_map_service.dart';
import 'package:openmaps/data/fakes/sample_data.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/location_sample.dart';
import 'package:openmaps/domain/ports/location_service.dart';
import 'package:openmaps/state/follow.dart';
import 'package:openmaps/state/map_startup.dart';
import 'package:openmaps/state/ports.dart';

/// A [LocationService] a test can drive: an optional last known fix, and
/// position/availability streams the test pushes to.
class _ControllableLocationService implements LocationService {
  _ControllableLocationService({this.last});
  LocationSample? last;

  final StreamController<LocationSample> _positions =
      StreamController<LocationSample>.broadcast();
  final StreamController<bool> _availability =
      StreamController<bool>.broadcast();

  @override
  Future<LocationSample?> lastKnown() async => last;

  @override
  Stream<LocationSample> positionStream() => _positions.stream;

  @override
  Stream<bool> availabilityStream() => _availability.stream;

  void emit(LocationSample sample) {
    last = sample;
    _positions.add(sample);
  }

  void setAvailability(bool available) => _availability.add(available);

  Future<void> dispose() async {
    await _positions.close();
    await _availability.close();
  }
}

/// Runs the pending microtasks so the tracker's seed and the startup decision
/// settle.
Future<void> _settle() async {
  for (int i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('locks onto the device when a fix can be located', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(mapStartupProvider);
    await _settle();

    expect(container.read(followModeProvider), isTrue);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.camera.target, SampleData.origin);
    expect(map.camera.zoom, FollowController.locationZoom);
  });

  test('falls back to Germany when the device cannot be located', () async {
    final _ControllableLocationService location = _ControllableLocationService(
      last: null,
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(location)],
    );
    addTearDown(() async {
      container.dispose();
      await location.dispose();
    });

    container.read(mapStartupProvider);
    await _settle();
    location.setAvailability(false);
    await _settle();

    expect(container.read(followModeProvider), isFalse);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.camera.target, germanyCamera.target);
    expect(map.camera.zoom, germanyCamera.zoom);
  });

  test('locks on when permission is granted before the first fix', () async {
    final _ControllableLocationService location = _ControllableLocationService(
      last: null,
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(location)],
    );
    addTearDown(() async {
      container.dispose();
      await location.dispose();
    });

    container.read(mapStartupProvider);
    await _settle();
    location.setAvailability(true);
    await _settle();

    expect(container.read(followModeProvider), isTrue);
    // Follow is armed; the camera glides once a fix actually arrives.
    location.emit(const LocationSample(position: LatLon(48.1, 11.6)));
    await _settle();
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.camera.target, const LatLon(48.1, 11.6));
  });

  test('a decision is made once; a later fix does not re-lock', () async {
    final _ControllableLocationService location = _ControllableLocationService(
      last: null,
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(location)],
    );
    addTearDown(() async {
      container.dispose();
      await location.dispose();
    });

    container.read(mapStartupProvider);
    await _settle();
    location.setAvailability(false);
    await _settle();
    expect(container.read(followModeProvider), isFalse);

    // Permission granted later in the session must not silently take over the
    // camera the user is looking at; the locate button is the way back.
    location.setAvailability(true);
    location.emit(const LocationSample(position: LatLon(48.1, 11.6)));
    await _settle();

    expect(container.read(followModeProvider), isFalse);
    final FakeMapService map =
        container.read(mapServiceProvider) as FakeMapService;
    expect(map.camera.target, germanyCamera.target);
  });
}
