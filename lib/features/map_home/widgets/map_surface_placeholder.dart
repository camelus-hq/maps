import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

/// Stand-in for the map surface until the Mapbox adapter lands (M2).
///
/// Intentionally plain: no Google look, no map imagery.
class MapSurfacePlaceholder extends StatelessWidget {
  const MapSurfacePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = MediaQuery.platformBrightnessOf(context);
    final Color background = brightness == Brightness.dark
        ? AppColors.mapPlaceholderDark
        : AppColors.mapPlaceholder;
    return ColoredBox(
      color: background,
      child: Center(child: Text(context.l10n.mapSurfacePlaceholder)),
    );
  }
}
