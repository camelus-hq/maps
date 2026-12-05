import '../../domain/entities/cycling_options.dart';
import '../../domain/entities/walking_options.dart';
import '../../domain/ports/route_preferences.dart';

/// In-memory [RoutePreferences] for tests and keyless runs.
class FakeRoutePreferences implements RoutePreferences {
  CyclingOptions cycling = CyclingOptions.defaults;
  WalkingOptions walking = WalkingOptions.defaults;

  int cyclingSaves = 0;
  int walkingSaves = 0;

  @override
  Future<CyclingOptions> loadCycling() async => cycling;

  @override
  Future<WalkingOptions> loadWalking() async => walking;

  @override
  Future<void> saveCycling(CyclingOptions options) async {
    cycling = options;
    cyclingSaves++;
  }

  @override
  Future<void> saveWalking(WalkingOptions options) async {
    walking = options;
    walkingSaves++;
  }
}
