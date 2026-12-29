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
  String get onboardingAlphaTitle => 'Willkommen in der Alpha';

  @override
  String get onboardingAlphaBody =>
      'Camelus Maps ist Alpha-Software: Rechne mit Ecken und Kanten und dem einen oder anderen Fehler. Wenn etwas schiefgeht, tippe oben rechts auf das rote Alpha-Banner, um den Fehler zu melden.';

  @override
  String get onboardingAlphaRegionsTitle => 'Derzeit verfügbar in';

  @override
  String get onboardingAlphaBannerHint => 'tippen für Feedback';

  @override
  String get regionGermany => 'Deutschland';

  @override
  String get regionPoland => 'Polen';

  @override
  String get regionAustria => 'Österreich';

  @override
  String get onboardingContinue => 'Verstanden';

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
  String get toward => 'In Richtung';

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
  String get settingsControlServer => 'Kontrollserver (MCP)';

  @override
  String get settingsControlServerSubtitle =>
      'Agenten und Tools können die App über dein Netzwerk steuern';

  @override
  String get settingsControlServerConnect => 'Verbindungsdetails';

  @override
  String get settingsControlServerConnectSubtitle =>
      'Adresse, Token und Verbindungsanleitung';

  @override
  String get settingsControlServerHelpTitle => 'Kontrollserver';

  @override
  String settingsControlServerHelpIntro(int port, int mcpPort) {
    return 'Wenn aktiviert, stellt die App auf Port $port und $mcpPort zwei Dinge bereit: einen JSON-Lines-Kontrollkanal (für die Bridge) und einen MCP-over-HTTP-Endpunkt. Ein Release-Build ist in deinem lokalen Netzwerk erreichbar; ein Entwicklungs-Build nur auf diesem Gerät über ADB.';
  }

  @override
  String get settingsControlServerHelpWarning =>
      'Jeder, der diese Ports erreichen kann, kann die ganze App steuern und ihre Daten lesen. Aktiviere den Server nur in einem vertrauenswürdigen Netzwerk und schalte ihn danach wieder aus.';

  @override
  String get settingsControlServerHelpDeviceAddress => 'Geräteadresse';

  @override
  String get settingsControlServerHelpNoNetwork =>
      'Mit keinem Netzwerk verbunden';

  @override
  String get settingsControlServerHelpMcpEndpoint => 'MCP-Endpunkt';

  @override
  String get settingsControlServerHelpControlPort => 'Kontrollport';

  @override
  String get settingsControlServerHelpToken => 'Token';

  @override
  String get settingsControlServerHelpTokenDev =>
      'In Entwicklungs-Builds nicht erforderlich';

  @override
  String get settingsControlServerHelpMcpClient =>
      'Zum MCP-Client hinzufügen (HTTP)';

  @override
  String get settingsControlServerHelpBridge =>
      'Oder die Bridge über das Netzwerk starten';

  @override
  String get settingsControlServerHelpAdb =>
      'Entwicklungs-Build (ADB-Portweiterleitung)';

  @override
  String get settingsControlServerCopy => 'Kopieren';

  @override
  String get settingsControlServerCopied => 'In die Zwischenablage kopiert';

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

  @override
  String get addFriendTitle => 'Freund hinzufügen';

  @override
  String get addFriendTabMyCode => 'Mein Code';

  @override
  String get addFriendTabScan => 'Scannen';

  @override
  String get addFriendSignInTitle => 'Melde dich an, um deinen Code zu zeigen';

  @override
  String get addFriendSignInBody =>
      'Deine Freunde fügen dich hinzu, indem sie deinen öffentlichen Nostr-Schlüssel scannen.';

  @override
  String get signInWithNostr => 'Mit Nostr anmelden';

  @override
  String get addFriendScanHint =>
      'Lass einen Freund dies scannen, um dich hinzuzufügen';

  @override
  String get addFriendPublicKeyLabel => 'DEIN ÖFFENTLICHER SCHLÜSSEL';

  @override
  String get addFriendCopyKey => 'Öffentlichen Schlüssel kopieren';

  @override
  String get addFriendPublicKeyNotice =>
      'Das ist dein öffentlicher Schlüssel — er kann bedenkenlos geteilt werden. Dein privater Schlüssel verlässt dieses Gerät nie.';

  @override
  String get addFriendPublicKeyCopied => 'Öffentlicher Schlüssel kopiert';

  @override
  String get addFriendCameraHint =>
      'Richte die Kamera auf den QR-Code des öffentlichen Nostr-Schlüssels (npub) deines Freundes oder füge den Schlüssel unten ein.';

  @override
  String get addFriendKeyHint => 'npub oder öffentlicher Hex-Schlüssel';

  @override
  String get addFriendAddThis => 'Diesen Freund hinzufügen';

  @override
  String get addFriendErrorEmpty =>
      'Scanne oder füge einen öffentlichen Nostr-Schlüssel ein.';

  @override
  String get addFriendErrorInvalid =>
      'Das ist kein öffentlicher Nostr-Schlüssel (npub… oder 64 Hex-Zeichen).';

  @override
  String get addFriendAdded => 'Freund hinzugefügt';

  @override
  String get addFriendCameraUnavailable => 'Kamera nicht verfügbar';

  @override
  String get addFriendCameraUnavailableBody =>
      'Dieses Gerät hat keine nutzbare Kamera. Füge stattdessen das npub unten ein.';

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get saveProfile => 'Profil speichern';

  @override
  String get profileSaved => 'Profil gespeichert';

  @override
  String get couldNotLoadYourProfile =>
      'Dein Profil konnte nicht geladen werden';

  @override
  String get relaysTitle => 'Relays';

  @override
  String get relaysIntro =>
      'Relays sind die Server, die deine Nostr-Aktivität transportieren. NIP-65-Relays können für deinen Posteingang (Lesen), deinen Postausgang (Veröffentlichen) oder beides dienen; DM-Relays empfangen deine verschlüsselten Nachrichten.';

  @override
  String get saveRelays => 'Relays speichern';

  @override
  String get relaysSaved => 'Relays gespeichert';

  @override
  String get couldNotLoadYourRelays =>
      'Deine Relays konnten nicht geladen werden';

  @override
  String get friendUpdatedJustNow => 'Gerade aktualisiert';

  @override
  String get friendNotSharing => 'Teilt gerade nicht';

  @override
  String friendDistanceAway(String distance) {
    return '$distance entfernt';
  }

  @override
  String friendAboutMinWalk(int minutes) {
    return ' · etwa $minutes Min. zu Fuß';
  }

  @override
  String friendSharingUntil(String time) {
    return 'Teilt bis $time';
  }

  @override
  String friendMinLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'noch $minutes Min.',
      one: 'noch 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String friendMessageName(String name) {
    return 'Nachricht an $name';
  }

  @override
  String get friendMessageHint =>
      'Nachrichten werden als private Nostr-Direktnachrichten mit Ende-zu-Ende-Verschlüsselung gesendet.';

  @override
  String get friendStoppedSharingTitle => 'Dieser Freund teilt nicht mehr';

  @override
  String get friendStoppedSharingBody =>
      'Der Standort ist nicht mehr sichtbar.';

  @override
  String get friendLiveLocationCategory => 'Live-Standort';

  @override
  String friendMessageSent(String name) {
    return 'Nachricht an $name gesendet';
  }

  @override
  String get live => 'Live';

  @override
  String get friendMessageFieldHint => 'Nachricht schreiben';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get send => 'Senden';

  @override
  String get manageFriendsTitle => 'Freunde verwalten';

  @override
  String get shareLiveLocation => 'Live-Standort teilen';

  @override
  String get friendsSignedOutTitle => 'Sieh, wo deine Freunde sind';

  @override
  String get friendsSignedOutBody =>
      'Melde dich mit Nostr an, um deinen Freunden zu folgen und deinen Live-Standort mit ihnen zu teilen.';

  @override
  String get couldNotLoadYourFriends =>
      'Deine Freunde konnten nicht geladen werden';

  @override
  String get friendsSectionLiveNow => 'JETZT LIVE';

  @override
  String get friendsSectionAll => 'ALLE FREUNDE';

  @override
  String get noFriendsYet => 'Noch keine Freunde';

  @override
  String get friendsEmptyBody =>
      'Füge Personen zu deiner \"Freunde\"-Liste hinzu, um deinen Live-Standort mit ihnen zu teilen.';

  @override
  String get addFriends => 'Freunde hinzufügen';

  @override
  String get friendLabel => 'Freund';

  @override
  String friendsLiveDistance(String distance) {
    return 'Live · $distance entfernt';
  }

  @override
  String friendsNotSharingName(String name) {
    return '$name teilt gerade nicht';
  }

  @override
  String get following => 'Gefolgt';

  @override
  String get manageFriendsSignIn =>
      'Melde dich mit Nostr an, um deine Freunde zu verwalten.';

  @override
  String get manageFriendsEmptyBody =>
      'Füge Personen aus den Konten hinzu, denen du folgst, oder scanne ihren npub-QR-Code. Nur diese Personen können deinen Live-Standort sehen.';

  @override
  String get remove => 'Entfernen';

  @override
  String manageFriendsRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String manageFriendsRemoveConfirm(String name) {
    return '$name entfernen?';
  }

  @override
  String get manageFriendsRemoveBody =>
      'Diese Person kann deinen Live-Standort dann nicht mehr sehen.';

  @override
  String get couldNotLoadFollowing =>
      'Gefolgte Konten konnten nicht geladen werden';

  @override
  String get followingFilterHint => 'Gefolgte Personen filtern';

  @override
  String get followingEmptyTitle => 'Du folgst noch niemandem';

  @override
  String get followingNoMatches => 'Keine Treffer';

  @override
  String get followingEmptyBody =>
      'Folge zuerst Personen auf Nostr und füge sie dann hier hinzu.';

  @override
  String get followingNoMatchesBody =>
      'Versuche einen anderen Namen oder Schlüssel.';

  @override
  String get followingAdded => 'Hinzugefügt';

  @override
  String followingAddedName(String name) {
    return '$name hinzugefügt';
  }

  @override
  String get manageFriendsPrivacyNote =>
      'Nur du kannst diese Liste sehen. Sie wird verschlüsselt in deinem eigenen Nostr-Set gespeichert, sodass Relays nie erfahren, wer deine Freunde sind.';

  @override
  String get profileRowSubtitle => 'Name, Bio und Bild';

  @override
  String get profileRelaysSubtitle =>
      'Wo deine Notizen und Nachrichten transportiert werden';

  @override
  String get profileFriendsSubtitle =>
      'Sieh, wer teilt, und teile deinen Standort';

  @override
  String get profilePublicNotice =>
      'Dein Profil und deine Relay-Listen sind öffentlich. Dein Live-Standort wird Ende-zu-Ende-verschlüsselt an die von dir gewählten Freunde gesendet — Relays sehen weder deine Koordinaten noch deinen Namen noch, wer du bist.';

  @override
  String get shareLiveTitle => 'Teile deinen Standort mit Freunden';

  @override
  String get shareLiveSubtitle =>
      'Du entscheidest, wer es sieht und wie lange.';

  @override
  String get shareLiveWithLabel => 'TEILEN MIT';

  @override
  String get shareLiveDurationLabel => 'WIE LANGE?';

  @override
  String shareLiveStopAt(String time) {
    return 'Das Teilen endet automatisch um $time.';
  }

  @override
  String get shareLiveStop => 'Teilen beenden';

  @override
  String get shareLiveNoneSelected => 'Niemand ausgewählt';

  @override
  String shareLiveSelectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get shareLiveSelectFriends => 'Wähle Freunde zum Teilen aus';

  @override
  String shareLiveWithFriends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mit $count Freunden live teilen',
      one: 'Mit 1 Freund live teilen',
    );
    return '$_temp0';
  }

  @override
  String get checkConnection =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get shareLiveNoFriendsBody =>
      'Füge Personen zu deiner Freunde-Liste hinzu, um deinen Standort mit ihnen zu teilen.';

  @override
  String get shareLiveSharingWithYou => 'Teilt live mit dir';

  @override
  String get shareLiveNobodyYet => 'Noch niemand';

  @override
  String shareLiveOnlyName(String name) {
    return 'Nur $name';
  }

  @override
  String shareLiveNameAnd(String first, String second) {
    return '$first und $second';
  }

  @override
  String shareLiveOnlyMore(String names, int count) {
    return 'Nur $names und $count weitere';
  }

  @override
  String shareLiveWhoCanSee(String who) {
    return '$who kann deinen Standort sehen';
  }

  @override
  String get shareLivePrivacyNote =>
      'Das Teilen wird für jeden Freund Ende-zu-Ende-verschlüsselt, und deine Freundesliste ist privat. Wer nicht ausgewählt ist, kann es nicht sehen.';

  @override
  String get shareLiveSignInTitle =>
      'Melde dich an, um deinen Standort zu teilen';

  @override
  String get shareLiveSignInBody =>
      'Der Live-Standort wird über Nostr mit Freunden geteilt, für jeden einzelnen verschlüsselt.';

  @override
  String get shareLiveStarted => 'Du teilst deinen Live-Standort';

  @override
  String get pushLiveShareSharing => 'teilt ihren Standort mit dir';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signInFailedDefault =>
      'Anmeldung fehlgeschlagen. Versuche es erneut.';

  @override
  String get signInTitle => 'Bei Nostr anmelden';

  @override
  String get signInBody =>
      'Eine Nostr-Identität lässt dich deinen Live-Standort mit Freunden teilen, für jeden einzelnen verschlüsselt.';

  @override
  String get signInSignerAppLabel => 'SIGNER-APP';

  @override
  String get signInWithSignerApp => 'Mit einer Signer-App anmelden';

  @override
  String get signInSignerAppHint =>
      'Genehmigt eine Anmeldeanfrage in einer installierten Nostr-Signer-App (zum Beispiel Amber) — dein Schlüssel gelangt nie in Maps.';

  @override
  String get signInBunkerLabel => 'BUNKER';

  @override
  String get signInWithBunker => 'Mit einem Bunker verbinden';

  @override
  String get signInPrivateKeyLabel => 'PRIVATER SCHLÜSSEL';

  @override
  String get signInPrivateKeyHint => 'nsec… oder 64-stelliger Hex-Schlüssel';

  @override
  String get signInWithPrivateKey => 'Mit einem privaten Schlüssel anmelden';

  @override
  String get signInPrivateKeyNotice =>
      'Dein privater Schlüssel verlässt dieses Gerät nie. Füge ihn nur in Apps ein, denen du vertraust.';

  @override
  String get signInNewTitle => 'Neu bei Nostr?';

  @override
  String get signInNewBody =>
      'Erstelle eine neue Identität — wir erzeugen die Schlüssel und führen dich durch dein Profil und deine Relays.';

  @override
  String get signInCreateIdentity => 'Neue Identität erstellen';

  @override
  String get signInApproveTitle => 'Verbindung genehmigen';

  @override
  String get signInOpenLink => 'Link öffnen';

  @override
  String get signUpTitle => 'Erstelle deine Identität';

  @override
  String signUpStep(int step) {
    return 'Schritt $step von 3';
  }

  @override
  String get signUpCreateFailed =>
      'Identität konnte nicht erstellt werden. Versuche es erneut.';

  @override
  String get signUpIdentityTitle => 'Neue Nostr-Identität erstellen';

  @override
  String get signUpIdentityBody =>
      'Wir erzeugen ein Schlüsselpaar auf diesem Gerät. Mit deinem öffentlichen Schlüssel finden dich andere; mit deinem privaten Schlüssel (nsec) meldest du dich an — niemand sonst sollte ihn je sehen.';

  @override
  String get signUpCreateMyIdentity => 'Meine Identität erstellen';

  @override
  String get signUpSaveKeyTitle => 'Speichere deinen privaten Schlüssel';

  @override
  String get signUpSaveKeyBody =>
      'Dies ist das einzige Mal, dass wir ihn anzeigen. Bewahre ihn sicher auf — damit kann jeder deine Identität kontrollieren, und ohne ihn kannst du dich nicht wieder anmelden.';

  @override
  String get signUpSavedKeyContinue =>
      'Ich habe meinen Schlüssel gespeichert — weiter';

  @override
  String get signUpProfileTitle => 'Dein Profil';

  @override
  String get signUpProfileBody =>
      'Füge einen Namen, eine kurze Bio und ein Bild hinzu, damit Freunde dich erkennen. All das kannst du später ändern.';

  @override
  String get signUpSaveAndContinue => 'Speichern und weiter';

  @override
  String get signUpSkip => 'Vorerst überspringen';

  @override
  String get signUpRelaysTitle => 'Deine Relays';

  @override
  String get signUpRelaysBody =>
      'Relays sind die Server, die deine Notizen und Nachrichten transportieren. Wir haben für beide Listen eine gute Standardeinstellung eingetragen; ändere sie jederzeit.';

  @override
  String get signUpFinish => 'Fertigstellen';

  @override
  String get signUpSetUpLater => 'Später einrichten';

  @override
  String get signUpDoneTitle => 'Alles bereit';

  @override
  String get signUpDoneBody =>
      'Deine Identität ist bereit. Finde Freunde, teile deinen Live-Standort und erkunde die Karte.';

  @override
  String get signUpGoToProfile => 'Zu meinem Profil';

  @override
  String get signUpPrivateKeyTitle => 'Privater Schlüssel (nsec)';

  @override
  String get signUpHidePrivateKey => 'Privaten Schlüssel ausblenden';

  @override
  String get signUpShowPrivateKey => 'Privaten Schlüssel anzeigen';

  @override
  String get signUpCopyKey => 'Schlüssel kopieren';

  @override
  String get signUpPrivateKeyCopied => 'Privater Schlüssel kopiert';

  @override
  String friendsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde live',
      one: '1 Freund live',
    );
    return '$_temp0';
  }

  @override
  String get friendsNoOneSharing => 'Gerade teilt kein Freund';

  @override
  String liveShareFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde',
      one: '1 Freund',
    );
    return '$_temp0';
  }

  @override
  String liveShareVisibleTo(String friends, String time, String left) {
    return 'Sichtbar für $friends bis $time ($left übrig)';
  }

  @override
  String get liveShareChooseSubtitle => 'Wähle, wer es sieht und wie lange.';

  @override
  String get liveShareActiveTitle => 'Du teilst deinen Live-Standort';

  @override
  String get liveShareOffTitle => 'Dein Live-Standort ist aus';

  @override
  String get liveShareStop => 'Stopp';

  @override
  String get liveShareShareLive => 'Live teilen';

  @override
  String get couldNotReadImage => 'Dieses Bild konnte nicht gelesen werden';

  @override
  String get imageFormatNotSupported =>
      'Dieses Bildformat wird nicht unterstützt';

  @override
  String get couldNotOpenPhotoPicker =>
      'Die Fotoauswahl konnte nicht geöffnet werden';

  @override
  String get avatarDragToMove => 'Ziehen zum Verschieben, schieben zum Zoomen';

  @override
  String get avatarTapToChange => 'Tippe auf ein Bild, um es zu ändern';

  @override
  String get avatarAddPicture => 'Profilbild hinzufügen';

  @override
  String get avatarOpening => 'Wird geöffnet…';

  @override
  String get avatarChangePhoto => 'Foto ändern';

  @override
  String get avatarChoosePhoto => 'Foto auswählen';

  @override
  String get couldNotReadImageRetry =>
      'Dieses Bild konnte nicht gelesen werden. Versuche ein anderes.';

  @override
  String get couldNotSaveProfile =>
      'Dein Profil konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNameHint => 'Dein Name';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioHint => 'Ein paar Worte über dich';

  @override
  String get profileFormPublicNotice =>
      'Dein Name, deine Bio und dein Bild sind öffentlich. Jeder kann sie sehen, und andere Apps können sie kopieren — stelle hier also nichts Privates ein.';

  @override
  String get qrNoCode => 'Noch kein Code zum Anzeigen';

  @override
  String get relaysKeepOne => 'Behalte mindestens ein Relay.';

  @override
  String get couldNotSaveRelays =>
      'Deine Relays konnten nicht gespeichert werden. Versuche es erneut.';

  @override
  String get relaysNip65Title => 'NIP-65-Relays';

  @override
  String get relaysNip65Body =>
      'Wo du Notizen veröffentlichst und liest. Markiere jedes Relay als Posteingang (Lesen), Postausgang (Veröffentlichen) oder beides.';

  @override
  String get relayMarkerBoth => 'Beides';

  @override
  String get relayMarkerInbox => 'Posteingang';

  @override
  String get relayMarkerOutbox => 'Postausgang';

  @override
  String get relaysDmTitle => 'Direktnachrichten-Relays';

  @override
  String get relaysDmBody =>
      'Wohin Freunde dir verschlüsselte (NIP-17) Nachrichten und Live-Standorte senden.';

  @override
  String get relaysPublicNotice =>
      'Deine Relay-Listen sind öffentlich. Jeder kann sehen, welche Relays du nutzt — das ist normal und so findet dich das Netzwerk.';

  @override
  String get relayErrorEnter => 'Gib eine Relay-URL ein.';

  @override
  String get relayErrorScheme => 'Eine Relay-URL beginnt mit wss:// oder ws://';

  @override
  String get relayErrorInvalid =>
      'Das sieht nicht nach einer gültigen Relay-URL aus.';

  @override
  String get removeRelay => 'Relay entfernen';

  @override
  String get couldNotLoadReviews => 'Bewertungen konnten nicht geladen werden';

  @override
  String get noReviewsYet => 'Noch keine Bewertungen';

  @override
  String get beFirstToReview => 'Sei der Erste, der bewertet';

  @override
  String get noFriendReviewsYet => 'Noch keine Bewertungen von Freunden';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bewertungen',
      one: '1 Bewertung',
    );
    return '$_temp0';
  }

  @override
  String reviewAverageLabel(String stars, String count) {
    return 'Bewertungsdurchschnitt $stars · $count';
  }

  @override
  String get friendReviewsShowing => 'Zeigt die Bewertungen deiner Freunde';

  @override
  String get friendReviewsRecommended => 'Von deinen Freunden empfohlen';

  @override
  String friendsReviewedPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde haben diesen Ort bewertet',
      one: '1 Freund hat diesen Ort bewertet',
    );
    return '$_temp0';
  }

  @override
  String get helpful => 'Hilfreich';

  @override
  String get shareReview => 'Bewertung teilen';

  @override
  String get reviewOptions => 'Bewertungsoptionen';

  @override
  String get reviewReported => 'Danke — diese Bewertung wurde gemeldet';

  @override
  String get editReview => 'Bewertung bearbeiten';

  @override
  String get report => 'Melden';

  @override
  String reviewedByShort(String name) {
    return '$name hat diesen Ort bewertet';
  }

  @override
  String get reviewCopied => 'Bewertung kopiert';

  @override
  String get reviewPublished => 'Bewertung veröffentlicht';

  @override
  String get reviewEditAnytime =>
      'Du kannst deine Bewertung jederzeit bearbeiten.';

  @override
  String get reviewHowWasVisit => 'Wie war dein Besuch?';

  @override
  String reviewOutOfFive(int stars) {
    return '$stars von 5';
  }

  @override
  String get reviewPricePerPerson => 'Preis pro Person';

  @override
  String get reviewYourReview => 'Deine Bewertung';

  @override
  String get reviewPlaceholder =>
      'Teile Einzelheiten zu deiner eigenen Erfahrung an diesem Ort';

  @override
  String get reviewAddPhotos => 'Fotos hinzufügen';

  @override
  String get reviewRemovePhoto => 'Foto entfernen';

  @override
  String get reviewVisibilityFriends => 'Mit Freunden teilen';

  @override
  String get reviewVisibilityPublic => 'Öffentliche Bewertung';

  @override
  String get reviewVisibilityFriendsBody =>
      'Nur deine Freunde können diese Bewertung sehen.';

  @override
  String get reviewVisibilityPublicBody => 'Jeder kann diese Bewertung sehen.';

  @override
  String get reviewChoosePrice =>
      'Wähle einen Preisbereich zum Veröffentlichen.';

  @override
  String get reviewFriendsUnavailable =>
      'Nur-Freunde-Bewertungen sind noch nicht verfügbar.';

  @override
  String get reviewPublish => 'Bewertung veröffentlichen';

  @override
  String get couldNotReadPhoto => 'Dieses Foto konnte nicht gelesen werden';

  @override
  String get reviewRatingPoor => 'Schlecht';

  @override
  String get reviewRatingFair => 'Mäßig';

  @override
  String get reviewRatingGood => 'Gut';

  @override
  String get reviewRatingGreat => 'Sehr gut';

  @override
  String get reviewRatingExcellent => 'Ausgezeichnet';

  @override
  String get feedbackThanks => 'Danke! Dein Feedback wurde gesendet.';

  @override
  String get feedbackSend => 'Feedback senden';

  @override
  String get feedbackIntro =>
      'Dein Bericht geht Ende-zu-Ende-verschlüsselt direkt an das OpenMaps-Team. Bitte beschreibe dein Problem und ergänze eine User Story.\n\n';

  @override
  String get feedbackExamplePrefix => 'Beispiel-User-Story: ';

  @override
  String get feedbackExampleAsA => '„Als ';

  @override
  String get feedbackExampleUser => 'Nutzer';

  @override
  String get feedbackExampleWant => ', möchte ich ';

  @override
  String get feedbackExampleSeeLocation =>
      'meinen Standort auf der Karte sehen';

  @override
  String get feedbackExampleSoThat => ' damit ich ';

  @override
  String get feedbackExampleNavigate => 'einfach navigieren kann';

  @override
  String get feedbackExampleEnd => '.“';

  @override
  String get feedbackHint =>
      'Was ist passiert?\nWas hast du erwartet?\nUser Story';

  @override
  String get feedbackNotConfigured =>
      'Feedback ist in diesem Build nicht eingerichtet — es wurde kein Empfängerschlüssel konfiguriert.';

  @override
  String get feedbackAnonymous =>
      'Du bist nicht angemeldet, daher wird dieser Bericht von einer anonymen Identität gesendet.';

  @override
  String get feedbackSending => 'Wird gesendet…';

  @override
  String get feedbackScreenshot => 'Screenshot';

  @override
  String get sendAlphaFeedback => 'Alpha-Feedback senden';

  @override
  String get tripDetailTitle => 'Fahrt';

  @override
  String get tripDuration => 'Dauer';

  @override
  String get tripRecordedPoints => 'Aufgezeichnete Punkte';

  @override
  String get tripExportGpx => 'GPX exportieren';

  @override
  String get tripDelete => 'Fahrt löschen';

  @override
  String tripGpxExported(String path) {
    return 'GPX exportiert nach $path';
  }

  @override
  String get tripGpxClipboardFallback =>
      'In die Zwischenablage gespeichert (Dateiexport nicht verfügbar)';

  @override
  String get tripGpxCopied => 'GPX in die Zwischenablage kopiert';

  @override
  String get tripMissing => 'Diese Fahrt ist nicht mehr verfügbar';

  @override
  String get tripsEmptyRecordingOff =>
      'Noch keine Fahrten aufgezeichnet. Aktiviere die Aufzeichnung, um deine Routen zu speichern.';

  @override
  String get tripsEmpty =>
      'Noch keine Fahrten. Starte die Navigation, dann wird deine Route hier aufgezeichnet.';

  @override
  String get tripsRecordingOffTitle => 'Fahrtenaufzeichnung ist aus';

  @override
  String get tripsRecordingOffBody =>
      'Neue Fahrten werden nicht gespeichert. Aktiviere die Aufzeichnung wieder, um deine Routen zu behalten.';

  @override
  String get tripsRecordingEnable => 'Fahrtenaufzeichnung einschalten';

  @override
  String get updateAvailableTitle => 'Update verfügbar';

  @override
  String updateReadyBody(String version) {
    return 'OpenMaps $version kann installiert werden';
  }

  @override
  String get updateRequired => 'Erforderlich';

  @override
  String get updateWhatsNew => 'Was ist neu';

  @override
  String get updateDownloading => 'Update wird heruntergeladen…';

  @override
  String get updateLater => 'Später';

  @override
  String get updateInstalling => 'Wird installiert…';

  @override
  String get resetToDefaults => 'Auf Standard zurücksetzen';

  @override
  String get cycleOptionBike => 'Fahrrad';

  @override
  String get cycleOptionType => 'Typ';

  @override
  String get cycleOptionHills => 'Hügel';

  @override
  String get weightAvoid => 'Vermeiden';

  @override
  String get weightPrefer => 'Bevorzugen';

  @override
  String get cycleOptionAvoidBadSurfaces => 'Schlechte Oberflächen vermeiden';

  @override
  String get cycleOptionRoads => 'Straßen';

  @override
  String get weightPaths => 'Wege';

  @override
  String get cycleOptionSpeed => 'Geschwindigkeit';

  @override
  String get cycleOptionAvoidEdges => 'Sackgassen vermeiden';

  @override
  String get cycleOptionAvoidEdgesSubtitle => 'Sackgassen überspringen';

  @override
  String get walkOptionWalking => 'Zu Fuß';

  @override
  String get walkOptionSpeed => 'Gehgeschwindigkeit';

  @override
  String get walkOptionLit => 'Beleuchtete Straßen nutzen';

  @override
  String get walkOptionHills => 'Hügel nutzen';

  @override
  String get walkOptionMaxHiking => 'Maximale Wanderschwierigkeit';

  @override
  String get walkOptionPedestrianType => 'Fußgängertyp';

  @override
  String get walkTooltipSpeed =>
      'Bestimmt die Ankunftszeit, nicht die Route. Standard 5,1 km/h; Rollstuhl 4,0.';

  @override
  String get walkTooltipLit =>
      'Präferenz nach Einbruch der Dunkelheit. 0 ignoriert Beleuchtung; 1 meidet unbeleuchtete Straßen.';

  @override
  String get walkTooltipHills =>
      'Steigungspräferenz. 0 meidet Hügel; 1 nimmt den kürzeren hügeligen Weg.';

  @override
  String get walkTooltipHiking =>
      'Raueste erlaubte OSM-Wegestufe (sac_scale 0–6); 5 = anspruchsvolles Wandern.';

  @override
  String get walkTooltipType =>
      'Routing-Profil: Fuß, Rollstuhl (stufenlos, langsamer) oder Blind (zusätzliche Überquerungshinweise).';

  @override
  String walkWillingness(String value) {
    return '$value Bereitschaft';
  }

  @override
  String walkDifficulty(String value) {
    return '$value Schwierigkeit';
  }

  @override
  String minutesEarly(int minutes) {
    return '$minutes Min. früher';
  }

  @override
  String minutesLate(int minutes) {
    return '$minutes Min. zu spät';
  }

  @override
  String get transitCancelled => 'Ausgefallen';

  @override
  String get transitOnTime => 'Pünktlich';

  @override
  String get transitScheduled => 'Planmäßig';

  @override
  String get transitNow => 'jetzt';

  @override
  String transitMinAgo(int minutes) {
    return 'vor $minutes Min.';
  }

  @override
  String transitInMin(int minutes) {
    return 'in $minutes Min.';
  }

  @override
  String get transitLeaveNow => 'Jetzt losfahren';

  @override
  String get transitDepartAt => 'Abfahrt um';

  @override
  String get transitArriveBy => 'Ankunft bis';

  @override
  String get transitChooseTime => 'Uhrzeit wählen';

  @override
  String get transitPreviousMonth => 'Vorheriger Monat';

  @override
  String get transitNextMonth => 'Nächster Monat';

  @override
  String get transitSet => 'Festlegen';

  @override
  String get transitTime => 'Uhrzeit';

  @override
  String get transitEarlier => 'Früher';

  @override
  String get transitLater => 'Später';

  @override
  String get transitPrefer => 'Bevorzugen';

  @override
  String get transitRoute => 'Route';

  @override
  String get transitFewerTransfers => 'Weniger Umstiege';

  @override
  String get transitLessWalking => 'Weniger Fußweg';

  @override
  String get transitBikeToStop => 'Fahrrad zum Halt';

  @override
  String get transitBikeFromStop => 'Fahrrad vom Halt';

  @override
  String get transitMaxBikeToStop => 'Max. Fahrradzeit zum Halt';

  @override
  String get transitMaxBikeFromStop => 'Max. Fahrradzeit vom Halt';

  @override
  String get transitMaxBikeBody =>
      'Die längste Zeit, die du zu oder von einem Halt radelst. Länger lässt den Planer einen weiter entfernten Halt wählen.';

  @override
  String get transitUpTo => 'Bis zu';

  @override
  String transitMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get transitLessTime => 'Weniger Zeit';

  @override
  String get transitMoreTime => 'Mehr Zeit';

  @override
  String get couldNotFindJourney => 'Keine Verbindung gefunden';

  @override
  String get noJourneysFound => 'Keine Verbindungen für diese Zeit gefunden.';

  @override
  String transitDeparturesFrom(String stop) {
    return 'Von $stop';
  }

  @override
  String get couldNotLoadDepartures => 'Abfahrten konnten nicht geladen werden';

  @override
  String get noMoreDepartures => 'Heute keine weiteren Abfahrten';

  @override
  String get transitDeparting => 'Fährt ab';

  @override
  String transitDeparts(String time) {
    return 'Abfahrt $time';
  }

  @override
  String transitWait(String duration) {
    return 'Warten $duration';
  }

  @override
  String transitToHeadsign(String headsign) {
    return 'nach $headsign';
  }

  @override
  String transitStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Halte',
      one: '1 Halt',
    );
    return '$_temp0';
  }

  @override
  String get transitCurrentPosition => 'Aktuelle Position';

  @override
  String platformTrack(String track) {
    return 'Gleis $track';
  }

  @override
  String transitToDestination(String destination) {
    return 'nach $destination';
  }

  @override
  String get noDeparturesForStop => 'Keine Abfahrten für diesen Halt gefunden';

  @override
  String get earlierDepartures => 'Frühere Abfahrten';

  @override
  String get laterDepartures => 'Spätere Abfahrten';

  @override
  String get backToDepartures => 'Zurück zu den Abfahrten';

  @override
  String get couldNotLoadTrain => 'Der Zug konnte nicht geladen werden';

  @override
  String get transitMonthJanuary => 'Januar';

  @override
  String get transitMonthFebruary => 'Februar';

  @override
  String get transitMonthMarch => 'März';

  @override
  String get transitMonthApril => 'April';

  @override
  String get transitMonthMay => 'Mai';

  @override
  String get transitMonthJune => 'Juni';

  @override
  String get transitMonthJuly => 'Juli';

  @override
  String get transitMonthAugust => 'August';

  @override
  String get transitMonthSeptember => 'September';

  @override
  String get transitMonthOctober => 'Oktober';

  @override
  String get transitMonthNovember => 'November';

  @override
  String get transitMonthDecember => 'Dezember';

  @override
  String get transitWeekdayMon => 'Mo';

  @override
  String get transitWeekdayTue => 'Di';

  @override
  String get transitWeekdayWed => 'Mi';

  @override
  String get transitWeekdayThu => 'Do';

  @override
  String get transitWeekdayFri => 'Fr';

  @override
  String get transitWeekdaySat => 'Sa';

  @override
  String get transitWeekdaySun => 'So';

  @override
  String get placeOpeningHours => 'Öffnungszeiten';

  @override
  String get placeEveryDay => 'Täglich';

  @override
  String get placeOpen24Hours => '24 Stunden geöffnet';

  @override
  String get photosEmpty => 'Noch keine Fotos';

  @override
  String get photoFromOsm => 'Foto von OpenStreetMap';

  @override
  String get photoUnavailable => 'Foto nicht verfügbar';

  @override
  String osmTagsTitle(int count) {
    return 'OpenStreetMap-Tags ($count)';
  }

  @override
  String get paymentSection => 'Zahlung';

  @override
  String get paymentNotListed => 'Zahlungsmöglichkeiten nicht angegeben';

  @override
  String paymentNotAccepted(String methods) {
    return 'Nicht akzeptiert: $methods';
  }

  @override
  String get paymentCards => 'Karten';

  @override
  String get paymentCreditCards => 'Kreditkarten';

  @override
  String get paymentDebitCards => 'Debitkarten';

  @override
  String paymentOnly(String name) {
    return '$name (nur)';
  }

  @override
  String get catBar => 'Bars';

  @override
  String get catBiergarten => 'Biergarten';

  @override
  String get catCafe => 'Cafés';

  @override
  String get catFastFood => 'Fast Food';

  @override
  String get catFoodCourt => 'Food-Court';

  @override
  String get catIceCream => 'Eiscreme';

  @override
  String get catPub => 'Pubs';

  @override
  String get catRestaurant => 'Restaurants';

  @override
  String get catBicycleParking => 'Fahrradparkplätze';

  @override
  String get catBicycleRepairStation => 'Fahrrad-Reparaturstationen';

  @override
  String get catBicycleRental => 'Fahrradverleih';

  @override
  String get catBicycleWash => 'Fahrradwaschanlagen';

  @override
  String get catBoatRental => 'Bootsverleih';

  @override
  String get catBoatSharing => 'Bootssharing';

  @override
  String get catBoatStorage => 'Bootslager';

  @override
  String get catBusStation => 'Busbahnhöfe';

  @override
  String get catCarRental => 'Autovermietung';

  @override
  String get catCarSharing => 'Carsharing';

  @override
  String get catCarWash => 'Autowaschanlagen';

  @override
  String get catChargingStation => 'Ladestationen';

  @override
  String get catCompressedAir => 'Druckluft';

  @override
  String get catDriverTraining => 'Fahrschulen';

  @override
  String get catFerryTerminal => 'Fährterminals';

  @override
  String get catFuel => 'Tankstellen';

  @override
  String get catGritBin => 'Streugutbehälter';

  @override
  String get catMotorcycleParking => 'Motorradparkplätze';

  @override
  String get catParking => 'Parkplätze';

  @override
  String get catParkingEntrance => 'Parkhauseinfahrten';

  @override
  String get catParkingSpace => 'Parkplätze';

  @override
  String get catTaxi => 'Taxis';

  @override
  String get catVehicleInspection => 'Fahrzeugprüfstellen';

  @override
  String get catWeighbridge => 'Fahrzeugwaagen';

  @override
  String get catBbq => 'Grillplätze';

  @override
  String get catBench => 'Bänke';

  @override
  String get catCheckIn => 'Check-in';

  @override
  String get catDogToilet => 'Hundetoiletten';

  @override
  String get catDressingRoom => 'Umkleiden';

  @override
  String get catDrinkingWater => 'Trinkwasserstellen';

  @override
  String get catGiveBox => 'Gabenboxen';

  @override
  String get catLounge => 'Lounges';

  @override
  String get catMailroom => 'Posträume';

  @override
  String get catParcelLocker => 'Paketstationen';

  @override
  String get catShelter => 'Unterstände';

  @override
  String get catShower => 'Duschen';

  @override
  String get catTelephone => 'Telefone';

  @override
  String get catToilets => 'Toiletten';

  @override
  String get catWaterPoint => 'Wasserstellen';

  @override
  String get catWateringPlace => 'Tränken';

  @override
  String get catGrocery => 'Lebensmittel';

  @override
  String get catPark => 'Parks';

  @override
  String get catHotel => 'Hotels';

  @override
  String get catCollege => 'Hochschulen';

  @override
  String get catDancingSchool => 'Tanzschulen';

  @override
  String get catDrivingSchool => 'Fahrschulen';

  @override
  String get catFirstAidSchool => 'Erste-Hilfe-Schulen';

  @override
  String get catKindergarten => 'Kindergärten';

  @override
  String get catLanguageSchool => 'Sprachschulen';

  @override
  String get catLibrary => 'Bibliotheken';

  @override
  String get catMusicSchool => 'Musikschulen';

  @override
  String get catResearchInstitute => 'Forschungsinstitute';

  @override
  String get catSchool => 'Schulen';

  @override
  String get catSurfSchool => 'Surfschulen';

  @override
  String get catToyLibrary => 'Spielotheken';

  @override
  String get catTrafficPark => 'Verkehrsübungsplätze';

  @override
  String get catTraining => 'Schulungszentren';

  @override
  String get catUniversity => 'Universitäten';

  @override
  String get catClinic => 'Kliniken';

  @override
  String get catDentist => 'Zahnärzte';

  @override
  String get catDoctors => 'Ärzte';

  @override
  String get catHospital => 'Krankenhäuser';

  @override
  String get catNursingHome => 'Pflegeheime';

  @override
  String get catPharmacy => 'Apotheken';

  @override
  String get catSocialFacility => 'Soziale Einrichtungen';

  @override
  String get catVeterinary => 'Tierärzte';

  @override
  String get catAtm => 'Geldautomaten';

  @override
  String get catBank => 'Banken';

  @override
  String get catBureauDeChange => 'Wechselstuben';

  @override
  String get catMoneyTransfer => 'Geldtransfer';

  @override
  String get catPaymentCentre => 'Zahlungsstellen';

  @override
  String get catPaymentTerminal => 'Zahlungsterminals';

  @override
  String get catArtsCentre => 'Kulturzentren';

  @override
  String get catCasino => 'Casinos';

  @override
  String get catCinema => 'Kinos';

  @override
  String get catCommunityCentre => 'Gemeindezentren';

  @override
  String get catConferenceCentre => 'Kongresszentren';

  @override
  String get catEventsVenue => 'Veranstaltungsorte';

  @override
  String get catExhibitionCentre => 'Ausstellungszentren';

  @override
  String get catFountain => 'Springbrunnen';

  @override
  String get catGambling => 'Glücksspiel';

  @override
  String get catMusicVenue => 'Musikclubs';

  @override
  String get catNightclub => 'Nachtclubs';

  @override
  String get catPlanetarium => 'Planetarien';

  @override
  String get catPublicBookcase => 'Offene Bücherschränke';

  @override
  String get catSocialCentre => 'Sozialzentren';

  @override
  String get catStage => 'Bühnen';

  @override
  String get catStudio => 'Studios';

  @override
  String get catTheatre => 'Theater';

  @override
  String get catCourthouse => 'Gerichte';

  @override
  String get catFireStation => 'Feuerwachen';

  @override
  String get catPolice => 'Polizei';

  @override
  String get catPostBox => 'Briefkästen';

  @override
  String get catPostDepot => 'Postdepots';

  @override
  String get catPostOffice => 'Postfilialen';

  @override
  String get catPrison => 'Gefängnisse';

  @override
  String get catRangerStation => 'Rangerstationen';

  @override
  String get catTownhall => 'Rathäuser';

  @override
  String get catRecycling => 'Recycling';

  @override
  String get catSanitaryDumpStation => 'Entsorgungsstationen';

  @override
  String get catWasteBasket => 'Abfalleimer';

  @override
  String get catWasteDisposal => 'Abfallentsorgung';

  @override
  String get catWasteTransferStation => 'Umladestationen';

  @override
  String get catAnimalBoarding => 'Tierpensionen';

  @override
  String get catAnimalShelter => 'Tierheime';

  @override
  String get catAnimalTraining => 'Tierausbildung';

  @override
  String get catBakingOven => 'Backhäuser';

  @override
  String get catClock => 'Uhren';

  @override
  String get catCrematorium => 'Krematorien';

  @override
  String get catDiveCentre => 'Tauchzentren';

  @override
  String get catFuneralHall => 'Trauerhallen';

  @override
  String get catGraveYard => 'Friedhöfe';

  @override
  String get catHuntingStand => 'Jagdkanzeln';

  @override
  String get catHydrant => 'Hydranten';

  @override
  String get catInternetCafe => 'Internetcafés';

  @override
  String get catKitchen => 'Küchen';

  @override
  String get catKneippWaterCure => 'Kneipp-Anlagen';

  @override
  String get catLounger => 'Liegen';

  @override
  String get catMarketplace => 'Marktplätze';

  @override
  String get catMonastery => 'Klöster';

  @override
  String get catMortuary => 'Leichenhallen';

  @override
  String get catPhotoBooth => 'Fotoautomaten';

  @override
  String get catPlaceOfWorship => 'Gotteshäuser';

  @override
  String get catPublicBath => 'Badehäuser';

  @override
  String get catVendingMachine => 'Verkaufsautomaten';

  @override
  String get catGroupSustenance => 'Gastronomie';

  @override
  String get catGroupEducation => 'Bildung';

  @override
  String get catGroupTransportation => 'Verkehr';

  @override
  String get catGroupFinancial => 'Finanzen';

  @override
  String get catGroupHealthcare => 'Gesundheit';

  @override
  String get catGroupEntertainmentCulture => 'Unterhaltung & Kultur';

  @override
  String get catGroupPublicService => 'Öffentlicher Dienst';

  @override
  String get catGroupFacilities => 'Einrichtungen';

  @override
  String get catGroupWasteManagement => 'Abfallwirtschaft';

  @override
  String get catGroupOtherAmenities => 'Weitere Einrichtungen';

  @override
  String get catGroupShopsLeisure => 'Geschäfte & Freizeit';

  @override
  String get transitModeBike => 'Fahrrad';

  @override
  String get transitModeCar => 'Auto';

  @override
  String get transitModeBus => 'Bus';

  @override
  String get transitModeCoach => 'Reisebus';

  @override
  String get transitModeTrolleybus => 'Obus';

  @override
  String get transitModeTram => 'Straßenbahn';

  @override
  String get transitModeSubway => 'U-Bahn';

  @override
  String get transitModeTrain => 'Zug';

  @override
  String get transitModeRegionalTrain => 'Regionalzug';

  @override
  String get transitModeHighSpeedTrain => 'Schnellzug';

  @override
  String get transitModeLongDistanceTrain => 'Fernzug';

  @override
  String get transitModeNightTrain => 'Nachtzug';

  @override
  String get transitModeSuburbanTrain => 'S-Bahn';

  @override
  String get transitModeFerry => 'Fähre';

  @override
  String get transitModeCableCar => 'Seilbahn';

  @override
  String get transitModeAerialLift => 'Sesselbahn';

  @override
  String get transitModeFunicular => 'Standseilbahn';

  @override
  String get transitModeMonorail => 'Monorail';

  @override
  String get pedestrianFoot => 'Fuß';

  @override
  String get pedestrianWheelchair => 'Rollstuhl';

  @override
  String get pedestrianBlind => 'Blind';

  @override
  String get bicycleRoad => 'Rennrad';

  @override
  String get bicycleHybrid => 'Trekking';

  @override
  String get bicycleCross => 'Cross';

  @override
  String get bicycleMountain => 'Mountainbike';

  @override
  String get weekdayMon => 'Mo';

  @override
  String get weekdayTue => 'Di';

  @override
  String get weekdayWed => 'Mi';

  @override
  String get weekdayThu => 'Do';

  @override
  String get weekdayFri => 'Fr';

  @override
  String get weekdaySat => 'Sa';

  @override
  String get weekdaySun => 'So';

  @override
  String get hoursClosed => 'Geschlossen';

  @override
  String get hours24 => '24 Stunden';

  @override
  String get free => 'Kostenlos';

  @override
  String get paymentCash => 'Bargeld';

  @override
  String get paymentCoins => 'Münzen';

  @override
  String get paymentBanknotes => 'Banknoten';

  @override
  String get paymentCheque => 'Scheck';

  @override
  String get paymentContactless => 'Kontaktlos';

  @override
  String get paymentQrCode => 'QR-Code';

  @override
  String get paymentMembershipCard => 'Mitgliedskarte';

  @override
  String get paymentElectronicPurse => 'Elektronische Geldbörse';

  @override
  String get paymentStoredValueCard => 'Guthabenkarte';

  @override
  String get paymentFuelCards => 'Tankkarten';

  @override
  String get voiceSearch => 'Sprachsuche';

  @override
  String get assistantListening => 'Ich höre zu…';

  @override
  String get assistantThinking => 'Denke nach…';

  @override
  String get assistantSpeaking => 'Spreche…';

  @override
  String assistantRunningTool(String name) {
    return 'Führe $name aus…';
  }

  @override
  String get assistantTypeHint => 'Anfrage eingeben';

  @override
  String get assistantSend => 'Senden';

  @override
  String get assistantError => 'Der Assistent ist nicht verfügbar';

  @override
  String get assistantProviderMissing =>
      'Füge in den Einstellungen einen Inferenz-Anbieter hinzu, um den Sprachassistenten zu nutzen.';

  @override
  String get assistantOpenSettings => 'Einstellungen öffnen';

  @override
  String get assistantMicStart => 'Sprechen';

  @override
  String get assistantMicStop => 'Aufnahme stoppen';

  @override
  String get assistantVoiceUnavailable =>
      'Spracheingabe ist hier nicht verfügbar – stattdessen tippen.';

  @override
  String get assistantSetUpVoice => 'Sprache einrichten';

  @override
  String get settingsAiVoiceModel => 'Sprachmodell';

  @override
  String get speechModelTitle => 'Offline-Sprachmodell';

  @override
  String get speechModelIntro =>
      'Sprache wird auf diesem Gerät umgewandelt, es verlässt also nichts das Telefon. Nur der Text geht an deinen Inferenz-Anbieter.';

  @override
  String get speechModelNotInstalled => 'Nicht installiert';

  @override
  String get speechModelInstalled => 'Installiert';

  @override
  String get speechModelCredit =>
      'Fluid Speech Mini von FluidVoice · CC BY 4.0';

  @override
  String get speechKindRuntime => 'Sprach-Engine';

  @override
  String get speechKindMicrophone => 'Mikrofonzugriff';

  @override
  String get speechKindStorage => 'Speicherplatz';

  @override
  String get speechKindNetwork => 'Download-Quelle';

  @override
  String get speechKindModel => 'Modelldatei';

  @override
  String get speechStatePass => 'Bereit';

  @override
  String get speechStateWarn => 'Nicht verfügbar';

  @override
  String get speechStateFail => 'Fehlt';

  @override
  String get speechStateUnknown => 'Unbekannt';

  @override
  String get speechMicrophoneDenied => 'Nicht erteilt';

  @override
  String speechStorageFree(String size) {
    return '$size frei';
  }

  @override
  String speechStorageNeeded(String size) {
    return '$size benötigt';
  }

  @override
  String get speechRuntimeMissingNote =>
      'Dieser Build hat noch keine On-Device-Sprach-Engine, Spracheingabe ist daher nicht möglich. Du kannst das Modell trotzdem herunterladen, damit es bereit ist.';

  @override
  String get speechDownload => 'Modell herunterladen';

  @override
  String get speechResume => 'Download fortsetzen';

  @override
  String get speechCancel => 'Download abbrechen';

  @override
  String get speechRemove => 'Modell entfernen';

  @override
  String get speechDownloading => 'Wird heruntergeladen…';

  @override
  String speechProgress(String received, String total) {
    return '$received von $total';
  }

  @override
  String get settingsAiSection => 'KI-Assistent';

  @override
  String get settingsAiProvider => 'Inferenz-Anbieter';

  @override
  String get settingsAiProviderNotConfigured => 'Nicht konfiguriert';

  @override
  String settingsAiProviderSummary(String model, String host) {
    return '$model · $host';
  }

  @override
  String get settingsAiVoiceSearch => 'Sprachsuche';

  @override
  String get settingsAiVoiceSearchSubtitle =>
      'Tippe auf das Mikrofon in der Suchleiste und sprich: Der Assistent kann suchen und die Karte für dich steuern.';

  @override
  String get settingsAiProviderIntro =>
      'Verbinde den Assistenten mit einem beliebigen OpenAI-kompatiblen Chat-Endpunkt. Gib die Basis-URL, die Modell-ID und, falls nötig, einen API-Schlüssel ein.';

  @override
  String get settingsAiBaseUrl => 'Basis-URL';

  @override
  String get settingsAiBaseUrlHint => 'https://api.example.com/v1';

  @override
  String get settingsAiModel => 'Modell';

  @override
  String get settingsAiModelHint => 'gpt-4o-mini';

  @override
  String get settingsAiApiKey => 'API-Schlüssel';

  @override
  String get settingsAiApiKeyHint => 'Optional';

  @override
  String get settingsAiSystemPrompt => 'System-Prompt';

  @override
  String get settingsAiSystemPromptHint =>
      'Optionale Anweisungen für den Assistenten';

  @override
  String get settingsAiSaved => 'Inferenz-Anbieter gespeichert';
}
