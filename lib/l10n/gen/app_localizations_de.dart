// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Maps';

  @override
  String get settingsLanguageSection => 'Sprache';

  @override
  String get languageSystem => 'Systemstandard';

  @override
  String get languageSystemSubtitle =>
      'Verwendet die Gerätesprache, wenn sie unterstützt wird';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languagePolish => 'Polnisch';

  @override
  String get onboardingWelcome => 'Willkommen bei Camelus Maps';

  @override
  String get onboardingTagline =>
      'Eine private, offene Karte zum Erkunden der Orte in deiner Umgebung.';

  @override
  String get onboardingAccept => 'Akzeptieren & fortfahren';

  @override
  String get onboardingLocationTitle => 'Standort aktivieren';

  @override
  String get onboardingLocationBody =>
      'Sieh deine Umgebung auf der Karte, suche nach Orten und erhalte Wegbeschreibungen.';

  @override
  String get onboardingLocationPrivacy =>
      'Dein Standort bleibt auf deinem Gerät.';

  @override
  String get onboardingAllowLocation => 'Standort erlauben & fortfahren';

  @override
  String get onboardingNotNow => 'Nicht jetzt';

  @override
  String get onboardingLegalPrefix =>
      'Indem du fortfährst, akzeptierst du unsere ';

  @override
  String get onboardingLegalAnd => ' und ';

  @override
  String get legalTerms => 'Nutzungsbedingungen';

  @override
  String get legalPrivacy => 'Datenschutzerklärung';

  @override
  String get searchHere => 'Hier suchen';

  @override
  String get voiceSearchComingSoon => 'Sprachsuche (demnächst)';

  @override
  String get you => 'Du';

  @override
  String get layers => 'Ebenen';

  @override
  String get compassNorthUpFollowing =>
      'Norden oben – tippen, um der Blickrichtung zu folgen';

  @override
  String get compassDirectionUp =>
      'Richtung oben – tippen, um Norden oben zu halten';

  @override
  String get compassResetBearing => 'Ausrichtung zurücksetzen';

  @override
  String get locationUnavailableLastKnown =>
      'Standort nicht verfügbar – letzter bekannter Standort wird angezeigt';

  @override
  String get followingLocation => 'Folgt deinem Standort';

  @override
  String get showMyLocation => 'Meinen Standort anzeigen';

  @override
  String get chooseCategories => 'Kategorien auswählen';

  @override
  String get mapType => 'Kartentyp';

  @override
  String get mapStyleDefault => 'Standard';

  @override
  String get mapStyleSatellite => 'Satellit';

  @override
  String get mapStyleTerrain => 'Gelände';

  @override
  String get traffic => 'Verkehr';

  @override
  String get trafficSubtitle => 'Echtzeit-Verkehrslage als Overlay';

  @override
  String get trafficOverlay => 'Verkehrs-Overlay';

  @override
  String get searchThisArea => 'Dieses Gebiet durchsuchen';

  @override
  String get nearby => 'In der Nähe';

  @override
  String get close => 'Schließen';

  @override
  String get couldNotLoadPlaces => 'Orte konnten nicht geladen werden';

  @override
  String noPlacesFoundWithin(String limit) {
    return 'Keine Orte gefunden innerhalb von $limit';
  }

  @override
  String tapToSearchNearbyHint(int pinned, int max) {
    return 'Tippen zum Suchen in der Nähe · lange drücken, um oben anzuheften ($pinned/$max)';
  }

  @override
  String pinLimitReached(int max) {
    return 'Du kannst bis zu $max Kategorien anheften';
  }

  @override
  String categoryPinned(String category) {
    return '$category angeheftet';
  }

  @override
  String categoryUnpinned(String category) {
    return '$category gelöst';
  }

  @override
  String get setHome => 'Zuhause festlegen';

  @override
  String get setWork => 'Arbeit festlegen';

  @override
  String get back => 'Zurück';

  @override
  String get searchUnavailable => 'Die Suche ist derzeit nicht verfügbar.';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get showOnMap => 'Auf der Karte anzeigen';

  @override
  String get noRecentSearches => 'Noch keine letzten Suchanfragen';

  @override
  String get savedHome => 'Zuhause';

  @override
  String get savedWork => 'Arbeit';

  @override
  String get add => 'Hinzufügen';

  @override
  String removeNamed(String name) {
    return '$name entfernen';
  }

  @override
  String get recent => 'Zuletzt';

  @override
  String get clearRecents => 'Verlauf löschen';

  @override
  String get search => 'Suchen';

  @override
  String get directions => 'Route';

  @override
  String get more => 'Mehr';

  @override
  String get removeFromRecent => 'Aus Verlauf entfernen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get tabExplore => 'Entdecken';

  @override
  String get tabContribute => 'Beitragen';

  @override
  String get friends => 'Freunde';

  @override
  String get recentTrips => 'Letzte Fahrten';

  @override
  String get savedPlacesTitle => 'Gespeichert';

  @override
  String get savedPlaces => 'Gespeicherte Orte';

  @override
  String get loadingSavedPlaces => 'Gespeicherte Orte werden geladen…';

  @override
  String get couldNotLoadSavedPlaces =>
      'Gespeicherte Orte konnten nicht geladen werden';

  @override
  String get noSavedPlaces => 'Noch keine gespeicherten Orte';

  @override
  String get contributionsUnavailable => 'Beiträge sind noch nicht verfügbar';

  @override
  String get contributionsSubtitle =>
      'Ortsvorschläge und Bearbeitungen folgen später';

  @override
  String get mapSurfacePlaceholder => 'Kartenoberfläche (Mapbox folgt in M2)';

  @override
  String get offlineMessage =>
      'Du bist offline. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get unsupportedCategoryProvider =>
      'Dieser Suchanbieter kann diese Kategorie nicht durchsuchen. Wähle in den Einstellungen einen anderen Anbieter.';

  @override
  String friendReviewPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte',
      one: '1 Ort',
    );
    return '$_temp0';
  }

  @override
  String get friendReviewLabel => 'Bewertung eines Freundes';

  @override
  String get friendReviewsLabel => 'Bewertungen von Freunden';

  @override
  String get save => 'Speichern';

  @override
  String get saved => 'Gespeichert';

  @override
  String get share => 'Teilen';

  @override
  String get writeReview => 'Bewertung schreiben';

  @override
  String get freeOfCharge => 'Kostenlos';

  @override
  String priceTooltip(String short, String value) {
    return '$short · etwa $value pro Person';
  }

  @override
  String get call => 'Anrufen';

  @override
  String get website => 'Webseite';

  @override
  String get tabDepartures => 'Abfahrten';

  @override
  String get tabOverview => 'Übersicht';

  @override
  String get tabReviews => 'Bewertungen';

  @override
  String get tabPhotos => 'Fotos';

  @override
  String get copyAddress => 'Adresse kopieren';

  @override
  String get wheelchairAccessible => 'Rollstuhlgerecht';

  @override
  String get notWheelchairAccessible => 'Nicht rollstuhlgerecht';

  @override
  String get noMoreDetails => 'Noch keine weiteren Details';

  @override
  String get removed => 'Entfernt';

  @override
  String get addressCopied => 'Adresse kopiert';

  @override
  String get noDialler => 'Keine Telefon-App verfügbar';

  @override
  String get noEmailApp => 'Keine E-Mail-App verfügbar';

  @override
  String get noBrowser => 'Kein Browser verfügbar';

  @override
  String get shareTextCopied => 'Freigabetext kopiert';

  @override
  String get takeawayAvailable => 'Zum Mitnehmen verfügbar';

  @override
  String get takeawayOnly => 'Nur zum Mitnehmen';

  @override
  String get noTakeaway => 'Kein Mitnehmen';

  @override
  String takeawayNamed(String value) {
    return 'Mitnehmen: $value';
  }

  @override
  String pickTargetHint(String target) {
    return 'Lange auf die Karte drücken, um das Ziel zu setzen ($target).';
  }

  @override
  String get modeCycle => 'Fahrrad';

  @override
  String get modeTransit => 'ÖPNV';

  @override
  String get modeWalk => 'Zu Fuß';

  @override
  String get modeDrive => 'Auto';

  @override
  String get start => 'Start';

  @override
  String get simulateGuidance => 'Navigation simulieren';

  @override
  String get couldNotFindRoute => 'Keine Route gefunden';

  @override
  String arrivesAt(String time) {
    return 'Ankunft $time';
  }

  @override
  String routeNumbered(int number, String duration) {
    return 'Route $number · $duration';
  }

  @override
  String get endpointStart => 'Start';

  @override
  String get endpointDestination => 'Ziel';

  @override
  String get endpointStop => 'Zwischenstopp';

  @override
  String get endpointNewStop => 'neuer Zwischenstopp';

  @override
  String get chooseStart => 'Start wählen';

  @override
  String get chooseDestination => 'Ziel wählen';

  @override
  String get addStop => 'Zwischenstopp hinzufügen';

  @override
  String get changeStop => 'Zwischenstopp ändern';

  @override
  String get yourLocation => 'Dein Standort';

  @override
  String get chooseOnMap => 'Auf der Karte wählen';

  @override
  String get longPressMap => 'Lange auf die Karte drücken';

  @override
  String get clear => 'Löschen';

  @override
  String get exitDirections => 'Route verlassen';

  @override
  String get routeOptions => 'Routenoptionen';

  @override
  String get swapStartDestination => 'Start und Ziel tauschen';

  @override
  String get clearRoute => 'Route löschen';

  @override
  String get removeStop => 'Zwischenstopp entfernen';

  @override
  String get done => 'Fertig';

  @override
  String get exit => 'Beenden';

  @override
  String get tripComplete => 'Fahrt abgeschlossen';

  @override
  String get locationUnavailable => 'Standort nicht verfügbar';

  @override
  String get routeOverview => 'Routenübersicht';

  @override
  String get recenter => 'Zentrieren';

  @override
  String get searchAlongRoute => 'Entlang der Route suchen';

  @override
  String get showTrafficOnMap => 'Verkehr auf der Karte anzeigen';

  @override
  String get showSatelliteMap => 'Satellitenkarte anzeigen';

  @override
  String get youHaveArrived => 'Du bist angekommen';

  @override
  String get rerouting => 'Route wird neu berechnet…';

  @override
  String get arrived => 'Angekommen';

  @override
  String walkTo(String destination) {
    return 'Zu Fuß zu $destination';
  }

  @override
  String get yourDestination => 'dein Ziel';

  @override
  String getOffAt(String stop) {
    return 'Aussteigen bei $stop';
  }

  @override
  String rideTo(String stop) {
    return 'Fahren bis $stop';
  }

  @override
  String boardLineTo(String line, String headsign) {
    return 'Einsteigen in $line Richtung $headsign';
  }

  @override
  String get statDistance => 'Strecke';

  @override
  String get statSpeed => 'Tempo';

  @override
  String get statToEnd => 'Bis zum Ziel';

  @override
  String get statAverageSpeed => 'Durchschnitt';

  @override
  String get statElapsed => 'Verstrichen';

  @override
  String get statTimeLeft => 'Restzeit';

  @override
  String get statArrives => 'Ankunft';

  @override
  String get statTotalDistance => 'Gesamtstrecke';

  @override
  String get statTotal => 'Gesamt';

  @override
  String transitToGo(String value, String unit) {
    return 'ÖPNV • $value $unit übrig';
  }

  @override
  String atDestination(String destination) {
    return 'bei $destination';
  }

  @override
  String get destination => 'Ziel';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsNotSignedIn => 'Nicht angemeldet';

  @override
  String get settingsSignInSubtitle =>
      'Melde dich an, um deinen Live-Standort zu teilen';

  @override
  String get settingsSignedIn => 'Angemeldet';

  @override
  String get signOut => 'Abmelden';

  @override
  String get signedOut => 'Abgemeldet';

  @override
  String get settingsDistanceUnits => 'Entfernungseinheiten';

  @override
  String get unitMetric => 'Metrisch';

  @override
  String get unitImperial => 'Imperial';

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsSearchProvider => 'Suchanbieter';

  @override
  String get settingsMapboxSubtitle => 'Mapbox Geocoding und Search Box';

  @override
  String get settingsMapboxNoToken =>
      'Benötigt ein Zugriffstoken – stattdessen wird OpenStreetMap verwendet';

  @override
  String get settingsOsmSubtitle =>
      'Photon-Suche und Overpass-Orte (kein Konto)';

  @override
  String get settingsCamelusSubtitle =>
      'Photon, Overpass, Valhalla und ÖPNV über camelus.app';

  @override
  String get settingsCamelusNoKey =>
      'Benötigt einen API-Schlüssel – stattdessen wird OpenStreetMap verwendet';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get off => 'Aus';

  @override
  String get settingsPushStatus => 'Push-Status';

  @override
  String get settingsPushNoBackend =>
      'Kein Push-Backend in diesem Build konfiguriert';

  @override
  String get settingsPushNotSupported =>
      'Auf dieser Plattform nicht unterstützt';

  @override
  String get settingsPushRegisteredFirebase => 'Über Firebase registriert';

  @override
  String get settingsPushPermissionDenied =>
      'Benachrichtigungen sind in den Systemeinstellungen nicht erlaubt';

  @override
  String get settingsPushWaitingServer =>
      'Registriert, warte auf den Server (Firebase)';

  @override
  String get settingsPushNotRegistered => 'Noch nicht registriert';

  @override
  String get settingsTripsToKeep => 'Aufzubewahrende Fahrten';

  @override
  String get settingsTripsKeepSubtitle =>
      'Die ältesten aufgezeichneten Fahrten werden automatisch gelöscht';

  @override
  String get settingsTripsRecordingOff =>
      'Aufzeichnung aus – neue Fahrten werden nicht gespeichert';

  @override
  String get settingsDeveloper => 'Entwickler';

  @override
  String get settingsShowOsmTags => 'Alle OpenStreetMap-Tags anzeigen';

  @override
  String get settingsShowOsmTagsSubtitle =>
      'Jeden rohen OSM-Tag im Detailblatt anzeigen';

  @override
  String get settingsAppUpdate => 'App-Aktualisierung';

  @override
  String settingsVersionCode(int code) {
    return 'Versionscode $code';
  }

  @override
  String settingsVersionName(String version, int code) {
    return '$version ($code)';
  }

  @override
  String get settingsInstallingUpdate => 'Aktualisierung wird installiert…';

  @override
  String get settingsInstallLatest => 'Installiere jetzt die neueste Version.';

  @override
  String settingsChangesMore(String first, int count) {
    return '$first  (+$count weitere)';
  }

  @override
  String settingsUpdateAvailable(String version) {
    return 'Update verfügbar – $version';
  }

  @override
  String get settingsUpdate => 'Aktualisieren';

  @override
  String get settingsUpdateCheckFailed =>
      'Aktualisierungen konnten nicht geprüft werden';

  @override
  String get settingsTryAgain => 'Versuche es später erneut.';

  @override
  String get settingsCheckingUpdates => 'Suche nach Aktualisierungen…';

  @override
  String get settingsUpToDate => 'Du bist auf dem neuesten Stand';

  @override
  String get settingsCheckUpdates => 'Nach Aktualisierungen suchen';

  @override
  String get settingsData => 'Daten';

  @override
  String get settingsClearRecentSearches => 'Letzte Suchanfragen löschen';

  @override
  String get settingsRecentCleared => 'Letzte Suchanfragen gelöscht';

  @override
  String get settingsAbout => 'Über OpenMaps';

  @override
  String get settingsOffline => 'Offline';

  @override
  String get settingsOfflineSubtitle =>
      'Suche und Routen benötigen eine Verbindung';

  @override
  String get settingsLegal => 'Rechtliches';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutMapData =>
      'Kartendaten © Mapbox und OpenStreetMap-Mitwirkende (ODbL). Suche über Mapbox oder OpenStreetMap (Photon + Overpass). Routing über Valhalla, öffentlicher Verkehr über Transitous (transitous.org/sources) oder die Camelus-Kartendienste.';

  @override
  String get aboutCamelus =>
      'Camelus Maps, offene Kartendaten mit sozialen Funktionen, gemacht zum Entdecken.';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get installedVersion => 'Installierte Version';

  @override
  String get addStopMenu => 'Stopp hinzufügen';

  @override
  String get openNow => 'Jetzt geöffnet';

  @override
  String get closingSoon => 'Schließt bald';

  @override
  String get openingSoon => 'Öffnet bald';

  @override
  String get closedNow => 'Jetzt geschlossen';

  @override
  String closesAt(String time) {
    return 'Schließt $time';
  }

  @override
  String opensAt(String time) {
    return 'Öffnet $time';
  }

  @override
  String get hoursNotListed => 'Öffnungszeiten nicht angegeben';
}
