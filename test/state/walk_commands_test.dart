import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/walking_options.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/route.dart';

void main() {
  late ProviderContainer container;
  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('route.walk stores the options and reports the effective set', () async {
    final registry = container.read(commandRegistryProvider);

    final Object? result = await registry.dispatch(
      'route.walk',
      <String, Object?>{
        'pedestrian_type': 'wheelchair',
        'use_lit': 1.0,
        'max_hiking_difficulty': 3,
      },
    );

    final WalkingOptions walking = container
        .read(routeControllerProvider)
        .walking;
    expect(walking.pedestrianType, PedestrianType.wheelchair);
    expect(walking.useLit, 1);
    expect(walking.maxHikingDifficulty, 3);
    expect(result, <String, Object?>{
      'pedestrian_type': 'wheelchair',
      'use_hills': 0.5,
      'use_lit': 1.0,
      'walking_speed': 4.0,
      'max_hiking_difficulty': 3,
    });
  });

  test('an explicit walking speed overrides the type default', () async {
    final registry = container.read(commandRegistryProvider);

    await registry.dispatch('route.walk', <String, Object?>{
      'walking_speed': 6,
    });

    final WalkingOptions walking = container
        .read(routeControllerProvider)
        .walking;
    expect(walking.walkingSpeed, 6);
    expect(walking.effectiveWalkingSpeed, 6);
  });

  test(
    'changing the type drops an explicit speed for the new default',
    () async {
      final registry = container.read(commandRegistryProvider);
      await registry.dispatch('route.walk', <String, Object?>{
        'walking_speed': 6,
      });

      await registry.dispatch('route.walk', <String, Object?>{
        'pedestrian_type': 'blind',
      });

      final WalkingOptions walking = container
          .read(routeControllerProvider)
          .walking;
      expect(walking.pedestrianType, PedestrianType.blind);
      expect(walking.walkingSpeed, isNull);
      expect(walking.effectiveWalkingSpeed, 5.1);
    },
  );

  test('hostile values are clamped, never nonsensical', () async {
    final registry = container.read(commandRegistryProvider);

    await registry.dispatch('route.walk', <String, Object?>{
      'use_hills': 5,
      'use_lit': -3,
      'walking_speed': 999,
      'max_hiking_difficulty': 99,
    });

    final WalkingOptions walking = container
        .read(routeControllerProvider)
        .walking;
    final Map<String, Object?> sent = walking.changedOptions();
    expect(sent['use_hills'], 1);
    expect(sent['use_lit'], 0);
    expect(sent['walking_speed'], 25);
    expect(sent['max_hiking_difficulty'], 6);
  });
}
