/// Lenient scalar readers for persisted/external JSON.
///
/// Persisted settings and hostile network payloads can carry a number as a
/// double, an int or a string; these helpers normalise all three and return
/// `null` (never throw) for anything else.
library;

/// [value] as a finite `double`, or `null`.
double? doubleFromJson(Object? value) => switch (value) {
  final num v => v.isFinite ? v.toDouble() : null,
  final String v => double.tryParse(v),
  _ => null,
};

/// [value] as an `int`, or `null`.
int? intFromJson(Object? value) => switch (value) {
  final num v => v.isFinite ? v.toInt() : null,
  final String v => int.tryParse(v),
  _ => null,
};
