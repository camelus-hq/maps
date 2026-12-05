import '../../../core/utils/json_value.dart';

/// Which kind of pedestrian is being routed — Valhalla's `pedestrian.type`.
///
/// The choice changes the cost model and some defaults: a wheelchair route
/// prefers step-free ways and walks slower, while a blind pedestrian gets extra
/// crossing/obstacle instructions (the routing graph is otherwise the same).
enum PedestrianType {
  foot,
  wheelchair,
  blind;

  /// The label shown in the picker.
  String get label => switch (this) {
    PedestrianType.foot => 'Foot',
    PedestrianType.wheelchair => 'Wheelchair',
    PedestrianType.blind => 'Blind',
  };

  /// Valhalla's default walking speed (km/h) for this pedestrian type:
  /// wheelchair 4.0, foot/blind 5.1.
  double get defaultSpeed => switch (this) {
    PedestrianType.wheelchair => 4.0,
    PedestrianType.foot || PedestrianType.blind => 5.1,
  };

  /// Parses a user/command value, tolerating case. Unknown values fall back to
  /// [PedestrianType.foot], which is also Valhalla's default, so a bad value can
  /// never disable routing.
  static PedestrianType parse(Object? raw) {
    if (raw is! String) {
      return PedestrianType.foot;
    }
    return switch (raw.trim().toLowerCase()) {
      'wheelchair' => PedestrianType.wheelchair,
      'blind' => PedestrianType.blind,
      _ => PedestrianType.foot,
    };
  }
}

/// The Valhalla pedestrian costing options exposed under the Walk travel mode.
///
/// These are the options Valhalla's `pedestrian` costing understands: who is
/// walking (foot / wheelchair / blind), how much hills and lit streets are
/// weighted, the walking speed the ETA is based on, and how rough a hiking
/// trail may be. Only options the walker actually changed are sent
/// ([changedOptions]) — except [maxHikingDifficulty], which we default to 5
/// rather than Valhalla's 1 so day-hiking trails stay routable.
class WalkingOptions {
  const WalkingOptions({
    this.pedestrianType = PedestrianType.foot,
    this.useHills = neutralUseHills,
    this.useLit = neutralUseLit,
    this.walkingSpeed,
    this.maxHikingDifficulty = defaultMaxHikingDifficulty,
  });

  /// The provider's own defaults (foot, 5.1 km/h, hiking difficulty 5).
  static const WalkingOptions defaults = WalkingOptions();

  /// Rebuilds options from a persisted [toJson] map (or a hostile value), so a
  /// stored preference survives a restart. Anything unreadable falls back to
  /// the default, and every weight/grade is bounded.
  factory WalkingOptions.fromJson(Object? raw) {
    if (raw is! Map) {
      return WalkingOptions.defaults;
    }
    return WalkingOptions(
      pedestrianType: PedestrianType.parse(raw['pedestrian_type']),
      useHills: (doubleFromJson(raw['use_hills']) ?? neutralUseHills).clamp(
        0,
        1,
      ),
      useLit: (doubleFromJson(raw['use_lit']) ?? neutralUseLit).clamp(0, 1),
      walkingSpeed: doubleFromJson(raw['walking_speed']),
      maxHikingDifficulty:
          (intFromJson(raw['max_hiking_difficulty']) ??
                  defaultMaxHikingDifficulty)
              .clamp(minHikingDifficulty, maxHikingDifficultyLimit),
    );
  }

  /// Valhalla's default `use_hills` (0.5) and `use_lit` (0).
  static const double neutralUseHills = 0.5;
  static const double neutralUseLit = 0.0;

  /// Valhalla's accepted `walking_speed` range, in km/h.
  static const double minWalkingSpeed = 0.5;
  static const double maxWalkingSpeed = 25;

  /// Valhalla's default `max_hiking_difficulty` (OSM `sac_scale` T1), and the
  /// permissive value this app starts from.
  static const int valhallaMaxHikingDifficulty = 1;
  static const int defaultMaxHikingDifficulty = 5;

  /// Valhalla's accepted `max_hiking_difficulty` range, in OSM `sac_scale`
  /// grades (0 = no hiking trails, 6 = difficult alpine hiking).
  static const int minHikingDifficulty = 0;
  static const int maxHikingDifficultyLimit = 6;

  /// Who is walking (`type`).
  final PedestrianType pedestrianType;

  /// Hills weighting: `0` avoids hills, `1` takes them when direct (`use_hills`).
  final double useHills;

  /// Lit-street weighting: `0` is indifferent, `1` avoids unlit streets
  /// (`use_lit`).
  final double useLit;

  /// An explicit walking speed in km/h (`walking_speed`), or `null` to use
  /// Valhalla's default for [pedestrianType] ([PedestrianType.defaultSpeed]).
  final double? walkingSpeed;

  /// The roughest OSM hiking trail grade allowed (`max_hiking_difficulty`).
  final int maxHikingDifficulty;

  /// The walking speed actually used: the explicit [walkingSpeed] or the chosen
  /// type's default, clamped to Valhalla's accepted range (0.5…25 km/h).
  double get effectiveWalkingSpeed =>
      (walkingSpeed ?? pedestrianType.defaultSpeed).clamp(
        minWalkingSpeed,
        maxWalkingSpeed,
      );

  WalkingOptions copyWith({
    PedestrianType? pedestrianType,
    double? useHills,
    double? useLit,
    double? walkingSpeed,
    int? maxHikingDifficulty,
    bool clearWalkingSpeed = false,
  }) => WalkingOptions(
    pedestrianType: pedestrianType ?? this.pedestrianType,
    useHills: useHills ?? this.useHills,
    useLit: useLit ?? this.useLit,
    walkingSpeed: clearWalkingSpeed
        ? null
        : (walkingSpeed ?? this.walkingSpeed),
    maxHikingDifficulty: maxHikingDifficulty ?? this.maxHikingDifficulty,
  );

  /// The full effective option set — what the UI shows and the form a control
  /// channel caller reads back.
  Map<String, Object?> toJson() => <String, Object?>{
    'pedestrian_type': pedestrianType.name,
    'use_hills': useHills.clamp(0, 1),
    'use_lit': useLit.clamp(0, 1),
    'walking_speed': effectiveWalkingSpeed,
    'max_hiking_difficulty': maxHikingDifficulty.clamp(
      minHikingDifficulty,
      maxHikingDifficultyLimit,
    ),
  };

  /// The `costing_options.pedestrian` overrides Valhalla should apply: only the
  /// options that differ from Valhalla's defaults. Weights are clamped and the
  /// hiking grade bounded so a hostile command value can never produce a
  /// nonsensical request.
  ///
  /// [maxHikingDifficulty] is the exception: it is compared against Valhalla's
  /// default (1), so the app's own default of 5 is sent until the walker changes
  /// it back.
  Map<String, Object?> changedOptions() {
    final Map<String, Object?> out = <String, Object?>{};
    if (pedestrianType != PedestrianType.foot) {
      out['type'] = pedestrianType.name;
    }
    if (useHills != neutralUseHills) {
      out['use_hills'] = useHills.clamp(0, 1);
    }
    if (useLit != neutralUseLit) {
      out['use_lit'] = useLit.clamp(0, 1);
    }
    if (walkingSpeed != null &&
        effectiveWalkingSpeed != pedestrianType.defaultSpeed) {
      out['walking_speed'] = effectiveWalkingSpeed;
    }
    if (maxHikingDifficulty != valhallaMaxHikingDifficulty) {
      out['max_hiking_difficulty'] = maxHikingDifficulty.clamp(
        minHikingDifficulty,
        maxHikingDifficultyLimit,
      );
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is WalkingOptions &&
      other.pedestrianType == pedestrianType &&
      other.useHills == useHills &&
      other.useLit == useLit &&
      other.walkingSpeed == walkingSpeed &&
      other.maxHikingDifficulty == maxHikingDifficulty;

  @override
  int get hashCode => Object.hash(
    pedestrianType,
    useHills,
    useLit,
    walkingSpeed,
    maxHikingDifficulty,
  );
}
