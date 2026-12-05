import 'dart:convert';

import '../../../domain/entities/cycling_options.dart';
import '../../../domain/entities/walking_options.dart';
import '../../../domain/ports/app_database.dart';
import '../../../domain/ports/route_preferences.dart';

/// [RoutePreferences] backed by the local [AppDatabase].
///
/// Each option set is stored under one `route.*Options` key as its JSON map, so
/// remembering the last bike/walk choices needs no schema change and both
/// backends store byte-for-byte the same thing. Unreadable values read back as
/// the defaults.
class DatabaseRoutePreferences implements RoutePreferences {
  DatabaseRoutePreferences({required this.database});

  final AppDatabase database;

  static const String cyclingKey = 'route.cyclingOptions';
  static const String walkingKey = 'route.walkingOptions';

  @override
  Future<CyclingOptions> loadCycling() async =>
      CyclingOptions.fromJson(await _read(cyclingKey));

  @override
  Future<WalkingOptions> loadWalking() async =>
      WalkingOptions.fromJson(await _read(walkingKey));

  @override
  Future<void> saveCycling(CyclingOptions options) =>
      database.writeSetting(cyclingKey, jsonEncode(options.toJson()));

  @override
  Future<void> saveWalking(WalkingOptions options) =>
      database.writeSetting(walkingKey, jsonEncode(options.toJson()));

  Future<Object?> _read(String key) async {
    final String? raw = await database.readSetting(key);
    if (raw == null) {
      return null;
    }
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }
}
