import '../entities/cycling_options.dart';
import '../entities/walking_options.dart';

/// Remembers the rider's and walker's last routing cost options so the bike and
/// walk panels open where the user left them, across app restarts.
///
/// Backed by the local app database; a fake is used in tests and keyless runs.
abstract interface class RoutePreferences {
  /// The last-used bicycle options, or [CyclingOptions.defaults].
  Future<CyclingOptions> loadCycling();

  /// The last-used pedestrian options, or [WalkingOptions.defaults].
  Future<WalkingOptions> loadWalking();

  /// Stores [options], replacing any previous value.
  Future<void> saveCycling(CyclingOptions options);

  /// Stores [options], replacing any previous value.
  Future<void> saveWalking(WalkingOptions options);
}
