import 'package:flutter/widgets.dart' show Locale;

import 'gen/app_localizations.dart';

/// The generated catalog for an ISO-639-1 [languageCode], falling back to
/// English for a code we do not ship.
///
/// For code that has no [BuildContext] and so cannot reach
/// [AppLocalizations.of] — the push background isolate, a service. Bounded to
/// the [AppLocalizations.supportedLocales] we actually ship, so an unexpected
/// code can never throw (the generated lookup does, for an unsupported locale).
///
/// Kept out of `l10n.dart` so a non-widget isolate can resolve a catalog without
/// pulling in the `material_ui` delegates that file also needs.
AppLocalizations localizationsForLanguageCode(String languageCode) {
  final String code = languageCode.trim().toLowerCase();
  for (final Locale locale in AppLocalizations.supportedLocales) {
    if (locale.languageCode == code) {
      return lookupAppLocalizations(locale);
    }
  }
  return lookupAppLocalizations(const Locale('en'));
}
