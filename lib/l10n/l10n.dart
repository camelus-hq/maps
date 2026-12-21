import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';
export 'localizations_lookup.dart' show localizationsForLanguageCode;

/// The localizations delegates the app installs.
///
/// Deliberately not [AppLocalizations.localizationsDelegates] (which pulls the
/// deprecated `flutter_localizations` Material/Cupertino delegates): this app is
/// built on `material_ui`, so the delegates must come from there for its widgets
/// to find their localizations. `GlobalMaterialLocalizations.delegates` bundles
/// the matching Material, Cupertino and Widgets delegates.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

/// Looks up the generated [AppLocalizations] for the current [context].
///
/// The app installs [AppLocalizations.delegate] in `MaterialApp`, so this is
/// the localized catalog in production. When the delegate is absent — a bare
/// `MaterialApp(home: …)` in a widget test, for example — it falls back to the
/// English catalog so a missing delegate can never crash a screen.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
