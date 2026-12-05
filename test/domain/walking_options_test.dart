import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/walking_options.dart';

void main() {
  test('defaults mirror Valhalla with a permissive hiking grade', () {
    const WalkingOptions options = WalkingOptions.defaults;
    expect(options.pedestrianType, PedestrianType.foot);
    expect(options.useHills, 0.5);
    expect(options.useLit, 0);
    // No explicit speed: the foot default (5.1 km/h) applies.
    expect(options.walkingSpeed, isNull);
    expect(options.effectiveWalkingSpeed, 5.1);
    // The app starts at difficulty 5, not Valhalla's 1.
    expect(options.maxHikingDifficulty, 5);
  });

  test('the default panel sends only the raised hiking grade', () {
    expect(WalkingOptions.defaults.changedOptions(), <String, Object?>{
      'max_hiking_difficulty': 5,
    });
  });

  test('only the changed options are sent', () {
    const WalkingOptions options = WalkingOptions(
      pedestrianType: PedestrianType.wheelchair,
      useHills: 0.8,
      useLit: 1,
      maxHikingDifficulty: 3,
    );
    expect(options.changedOptions(), <String, Object?>{
      'type': 'wheelchair',
      'use_hills': 0.8,
      'use_lit': 1.0,
      'max_hiking_difficulty': 3,
    });
  });

  test('the type default speed is omitted; an override is sent', () {
    const WalkingOptions wheelchair = WalkingOptions(
      pedestrianType: PedestrianType.wheelchair,
    );
    // The wheelchair default (4 km/h) is what Valhalla would apply anyway.
    expect(wheelchair.changedOptions()['walking_speed'], isNull);
    expect(wheelchair.effectiveWalkingSpeed, 4);

    expect(
      wheelchair.copyWith(walkingSpeed: 6).changedOptions()['walking_speed'],
      6,
    );
    // An explicit speed equal to the type default is a no-op, so it is omitted.
    expect(
      wheelchair.copyWith(walkingSpeed: 4).changedOptions()['walking_speed'],
      isNull,
    );
  });

  test('hostile weights/speed/grade are clamped, never nonsensical', () {
    const WalkingOptions options = WalkingOptions(
      useHills: 5,
      useLit: -2,
      walkingSpeed: 999,
      maxHikingDifficulty: 99,
    );
    final Map<String, Object?> changed = options.changedOptions();
    expect(changed['use_hills'], 1);
    expect(changed['use_lit'], 0);
    expect(changed['walking_speed'], 25);
    expect(changed['max_hiking_difficulty'], 6);
  });

  test('PedestrianType.parse is case-insensitive and falls back safely', () {
    expect(PedestrianType.parse('Wheelchair'), PedestrianType.wheelchair);
    expect(PedestrianType.parse('BLIND'), PedestrianType.blind);
    expect(PedestrianType.parse('foot'), PedestrianType.foot);
    expect(PedestrianType.parse('scooter'), PedestrianType.foot);
    expect(PedestrianType.parse(null), PedestrianType.foot);
    expect(PedestrianType.parse(7), PedestrianType.foot);
  });

  test('toJson reports the effective values', () {
    const WalkingOptions options = WalkingOptions(
      pedestrianType: PedestrianType.blind,
      walkingSpeed: 4.5,
      maxHikingDifficulty: 2,
    );
    expect(options.toJson(), <String, Object?>{
      'pedestrian_type': 'blind',
      'use_hills': 0.5,
      'use_lit': 0.0,
      'walking_speed': 4.5,
      'max_hiking_difficulty': 2,
    });
  });

  test('fromJson round-trips toJson and tolerates hostile input', () {
    const WalkingOptions options = WalkingOptions(
      pedestrianType: PedestrianType.wheelchair,
      useHills: 0.7,
      useLit: 1,
      walkingSpeed: 3.5,
      maxHikingDifficulty: 3,
    );
    expect(WalkingOptions.fromJson(options.toJson()), options);

    expect(WalkingOptions.fromJson(null), WalkingOptions.defaults);
    expect(WalkingOptions.fromJson(42), WalkingOptions.defaults);
    final WalkingOptions sanitized = WalkingOptions.fromJson(<String, Object?>{
      'pedestrian_type': 'scooter',
      'max_hiking_difficulty': 99,
    });
    expect(sanitized.pedestrianType, PedestrianType.foot);
    expect(sanitized.maxHikingDifficulty, 6);
  });
}
