import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/in_memory_app_database.dart';
import 'package:openmaps/data/local/database/database_route_preferences.dart';
import 'package:openmaps/domain/entities/cycling_options.dart';
import 'package:openmaps/domain/entities/walking_options.dart';

void main() {
  DatabaseRoutePreferences preferences(InMemoryAppDatabase database) =>
      DatabaseRoutePreferences(database: database);

  test('round-trips the remembered bike and walk options', () async {
    final InMemoryAppDatabase database = InMemoryAppDatabase();
    await preferences(database).saveCycling(
      const CyclingOptions(
        bicycleType: BicycleType.road,
        useHills: 0.7,
        cyclingSpeed: 22,
        useRoads: 0.8,
        avoidEdges: true,
      ),
    );
    await preferences(database).saveWalking(
      const WalkingOptions(
        pedestrianType: PedestrianType.blind,
        useHills: 0.6,
        useLit: 1,
        maxHikingDifficulty: 3,
      ),
    );

    final CyclingOptions cycling = await preferences(database).loadCycling();
    expect(cycling.bicycleType, BicycleType.road);
    expect(cycling.useHills, 0.7);
    expect(cycling.cyclingSpeed, 22);
    expect(cycling.useRoads, 0.8);
    expect(cycling.avoidEdges, isTrue);

    final WalkingOptions walking = await preferences(database).loadWalking();
    expect(walking.pedestrianType, PedestrianType.blind);
    expect(walking.useHills, 0.6);
    expect(walking.useLit, 1);
    expect(walking.maxHikingDifficulty, 3);
  });

  test('nothing stored reads back as the defaults', () async {
    final DatabaseRoutePreferences prefs = preferences(InMemoryAppDatabase());
    expect(await prefs.loadCycling(), CyclingOptions.defaults);
    expect(await prefs.loadWalking(), WalkingOptions.defaults);
  });

  test(
    'corrupt stored values read back as the defaults, never throw',
    () async {
      final InMemoryAppDatabase database = InMemoryAppDatabase();
      await database.writeSetting(DatabaseRoutePreferences.cyclingKey, '@@');
      await database.writeSetting(DatabaseRoutePreferences.walkingKey, '"x"');

      final DatabaseRoutePreferences prefs = preferences(database);
      expect(await prefs.loadCycling(), CyclingOptions.defaults);
      expect(await prefs.loadWalking(), WalkingOptions.defaults);
    },
  );
}
