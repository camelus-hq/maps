// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Mapy';

  @override
  String get settingsLanguageSection => 'Język';

  @override
  String get languageSystem => 'Domyślny systemowy';

  @override
  String get languageSystemSubtitle =>
      'Używa języka urządzenia, jeśli jest obsługiwany';

  @override
  String get languageEnglish => 'Angielski';

  @override
  String get languageGerman => 'Niemiecki';

  @override
  String get languagePolish => 'Polski';

  @override
  String get onboardingWelcome => 'Witaj w Camelus Maps';

  @override
  String get onboardingTagline =>
      'Prywatna, otwarta mapa do odkrywania miejsc wokół ciebie.';

  @override
  String get onboardingAccept => 'Zaakceptuj i kontynuuj';

  @override
  String get onboardingAlphaTitle => 'Witaj w wersji alpha';

  @override
  String get onboardingAlphaBody =>
      'Camelus Maps to wczesna wersja alpha — spodziewaj się niedociągnięć i okazjonalnych błędów. Jeśli coś pójdzie nie tak, dotknij czerwonego paska alpha w prawym górnym rogu, aby zgłosić problem.';

  @override
  String get onboardingAlphaRegionsTitle => 'Obecnie dostępne w';

  @override
  String get onboardingAlphaBannerHint => 'dotknij, by wysłać opinię';

  @override
  String get regionGermany => 'Niemcy';

  @override
  String get regionPoland => 'Polska';

  @override
  String get regionAustria => 'Austria';

  @override
  String get onboardingContinue => 'Rozumiem';

  @override
  String get onboardingLocationTitle => 'Włącz lokalizację';

  @override
  String get onboardingLocationBody =>
      'Zobacz swoją okolicę na mapie, wyszukuj miejsca i otrzymuj wskazówki nawigacji.';

  @override
  String get onboardingLocationPrivacy =>
      'Twoja lokalizacja pozostaje na urządzeniu.';

  @override
  String get onboardingAllowLocation => 'Zezwól na lokalizację i kontynuuj';

  @override
  String get onboardingNotNow => 'Nie teraz';

  @override
  String get onboardingLegalPrefix => 'Kontynuując, akceptujesz nasze ';

  @override
  String get onboardingLegalAnd => ' i ';

  @override
  String get legalTerms => 'Warunki korzystania';

  @override
  String get legalPrivacy => 'Polityka prywatności';

  @override
  String get searchHere => 'Szukaj tutaj';

  @override
  String get voiceSearchComingSoon => 'Wyszukiwanie głosowe (wkrótce)';

  @override
  String get you => 'Ty';

  @override
  String get layers => 'Warstwy';

  @override
  String get compassNorthUpFollowing =>
      'Północ u góry — dotknij, aby podążać za kierunkiem, w którym patrzysz';

  @override
  String get compassDirectionUp =>
      'Kierunek u góry — dotknij, aby utrzymać północ u góry';

  @override
  String get compassResetBearing => 'Zresetuj kierunek';

  @override
  String get locationUnavailableLastKnown =>
      'Lokalizacja niedostępna — pokazano ostatnią znaną lokalizację';

  @override
  String get followingLocation => 'Śledzenie Twojej lokalizacji';

  @override
  String get showMyLocation => 'Pokaż moją lokalizację';

  @override
  String get chooseCategories => 'Wybierz kategorie';

  @override
  String get mapType => 'Typ mapy';

  @override
  String get mapStyleDefault => 'Domyślna';

  @override
  String get mapStyleSatellite => 'Satelita';

  @override
  String get mapStyleTerrain => 'Teren';

  @override
  String get traffic => 'Ruch drogowy';

  @override
  String get trafficSubtitle => 'Nakładka z aktualnymi warunkami';

  @override
  String get trafficOverlay => 'Nakładka ruchu';

  @override
  String get searchThisArea => 'Przeszukaj ten obszar';

  @override
  String get nearby => 'W pobliżu';

  @override
  String get close => 'Zamknij';

  @override
  String get couldNotLoadPlaces => 'Nie udało się załadować miejsc';

  @override
  String noPlacesFoundWithin(String limit) {
    return 'Nie znaleziono miejsc w promieniu $limit';
  }

  @override
  String tapToSearchNearbyHint(int pinned, int max) {
    return 'Dotknij, aby wyszukać w pobliżu · przytrzymaj, aby przypiąć na górze ($pinned/$max)';
  }

  @override
  String pinLimitReached(int max) {
    return 'Możesz przypiąć maksymalnie $max kategorii';
  }

  @override
  String categoryPinned(String category) {
    return 'Przypięto $category';
  }

  @override
  String categoryUnpinned(String category) {
    return 'Odpięto $category';
  }

  @override
  String get setHome => 'Ustaw dom';

  @override
  String get setWork => 'Ustaw pracę';

  @override
  String get back => 'Wstecz';

  @override
  String get searchUnavailable => 'Wyszukiwanie jest teraz niedostępne.';

  @override
  String get noResults => 'Brak wyników';

  @override
  String get showOnMap => 'Pokaż na mapie';

  @override
  String get noRecentSearches => 'Brak ostatnich wyszukiwań';

  @override
  String get savedHome => 'Dom';

  @override
  String get savedWork => 'Praca';

  @override
  String get add => 'Dodaj';

  @override
  String removeNamed(String name) {
    return 'Usuń $name';
  }

  @override
  String get recent => 'Ostatnie';

  @override
  String get clearRecents => 'Wyczyść ostatnie';

  @override
  String get search => 'Szukaj';

  @override
  String get directions => 'Trasa';

  @override
  String get more => 'Więcej';

  @override
  String get removeFromRecent => 'Usuń z ostatnich';

  @override
  String get retry => 'Ponów';

  @override
  String get tabExplore => 'Odkrywaj';

  @override
  String get tabContribute => 'Współtwórz';

  @override
  String get friends => 'Znajomi';

  @override
  String get recentTrips => 'Ostatnie trasy';

  @override
  String get savedPlacesTitle => 'Zapisane';

  @override
  String get savedPlaces => 'Zapisane miejsca';

  @override
  String get loadingSavedPlaces => 'Ładowanie zapisanych miejsc…';

  @override
  String get couldNotLoadSavedPlaces =>
      'Nie udało się załadować zapisanych miejsc';

  @override
  String get noSavedPlaces => 'Brak zapisanych miejsc';

  @override
  String get contributionsUnavailable =>
      'Współtworzenie nie jest jeszcze dostępne';

  @override
  String get contributionsSubtitle =>
      'Sugestie miejsc i edycje pojawią się później';

  @override
  String get mapSurfacePlaceholder =>
      'Powierzchnia mapy (Mapbox pojawi się w M2)';

  @override
  String get offlineMessage =>
      'Jesteś offline. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get unsupportedCategoryProvider =>
      'Ten dostawca wyszukiwania nie obsługuje tej kategorii. Wybierz innego dostawcę w Ustawieniach.';

  @override
  String friendReviewPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miejsca',
      many: '$count miejsc',
      few: '$count miejsca',
      one: '1 miejsce',
    );
    return '$_temp0';
  }

  @override
  String get friendReviewLabel => 'Opinia znajomego';

  @override
  String get friendReviewsLabel => 'Opinie znajomych';

  @override
  String get save => 'Zapisz';

  @override
  String get saved => 'Zapisano';

  @override
  String get share => 'Udostępnij';

  @override
  String get writeReview => 'Napisz opinię';

  @override
  String get freeOfCharge => 'Bezpłatnie';

  @override
  String priceTooltip(String short, String value) {
    return '$short · około $value na osobę';
  }

  @override
  String get call => 'Zadzwoń';

  @override
  String get website => 'Strona internetowa';

  @override
  String get tabDepartures => 'Odjazdy';

  @override
  String get tabOverview => 'Przegląd';

  @override
  String get tabReviews => 'Opinie';

  @override
  String get tabPhotos => 'Zdjęcia';

  @override
  String get copyAddress => 'Kopiuj adres';

  @override
  String get wheelchairAccessible => 'Dostępne dla wózków inwalidzkich';

  @override
  String get notWheelchairAccessible => 'Niedostępne dla wózków inwalidzkich';

  @override
  String get noMoreDetails => 'Brak dalszych szczegółów';

  @override
  String get removed => 'Usunięto';

  @override
  String get addressCopied => 'Skopiowano adres';

  @override
  String get noDialler => 'Brak aplikacji do dzwonienia';

  @override
  String get noEmailApp => 'Brak aplikacji e-mail';

  @override
  String get noBrowser => 'Brak przeglądarki';

  @override
  String get shareTextCopied => 'Skopiowano tekst udostępniania';

  @override
  String get takeawayAvailable => 'Dostępne na wynos';

  @override
  String get takeawayOnly => 'Tylko na wynos';

  @override
  String get noTakeaway => 'Bez opcji na wynos';

  @override
  String takeawayNamed(String value) {
    return 'Na wynos: $value';
  }

  @override
  String pickTargetHint(String target) {
    return 'Przytrzymaj mapę, aby ustawić $target.';
  }

  @override
  String get modeCycle => 'Rower';

  @override
  String get modeTransit => 'Transport publiczny';

  @override
  String get modeWalk => 'Pieszo';

  @override
  String get modeDrive => 'Samochód';

  @override
  String get start => 'Start';

  @override
  String get simulateGuidance => 'Symuluj nawigację';

  @override
  String get couldNotFindRoute => 'Nie znaleziono trasy';

  @override
  String arrivesAt(String time) {
    return 'Przyjazd $time';
  }

  @override
  String routeNumbered(int number, String duration) {
    return 'Trasa $number · $duration';
  }

  @override
  String get endpointStart => 'początek';

  @override
  String get endpointDestination => 'cel';

  @override
  String get endpointStop => 'przystanek';

  @override
  String get endpointNewStop => 'nowy przystanek';

  @override
  String get chooseStart => 'Wybierz początek';

  @override
  String get chooseDestination => 'Wybierz cel';

  @override
  String get addStop => 'Dodaj przystanek';

  @override
  String get changeStop => 'Zmień przystanek';

  @override
  String get yourLocation => 'Twoja lokalizacja';

  @override
  String get chooseOnMap => 'Wybierz na mapie';

  @override
  String get longPressMap => 'Przytrzymaj mapę';

  @override
  String get clear => 'Wyczyść';

  @override
  String get exitDirections => 'Zamknij trasę';

  @override
  String get routeOptions => 'Opcje trasy';

  @override
  String get swapStartDestination => 'Zamień początek i cel';

  @override
  String get clearRoute => 'Wyczyść trasę';

  @override
  String get removeStop => 'Usuń przystanek';

  @override
  String get done => 'Gotowe';

  @override
  String get exit => 'Zakończ';

  @override
  String get tripComplete => 'Trasa zakończona';

  @override
  String get locationUnavailable => 'Lokalizacja niedostępna';

  @override
  String get routeOverview => 'Przegląd trasy';

  @override
  String get recenter => 'Wyśrodkuj';

  @override
  String get searchAlongRoute => 'Szukaj po drodze';

  @override
  String get showTrafficOnMap => 'Pokaż ruch na mapie';

  @override
  String get showSatelliteMap => 'Pokaż mapę satelitarną';

  @override
  String get toward => 'W kierunku';

  @override
  String get youHaveArrived => 'Dotarłeś na miejsce';

  @override
  String get rerouting => 'Wyznaczanie trasy na nowo…';

  @override
  String get arrived => 'Dotarłeś';

  @override
  String walkTo(String destination) {
    return 'Idź do $destination';
  }

  @override
  String get yourDestination => 'twój cel';

  @override
  String getOffAt(String stop) {
    return 'Wysiądź na $stop';
  }

  @override
  String rideTo(String stop) {
    return 'Jedź do $stop';
  }

  @override
  String boardLineTo(String line, String headsign) {
    return 'Wsiądź w $line do $headsign';
  }

  @override
  String get statDistance => 'Dystans';

  @override
  String get statSpeed => 'Prędkość';

  @override
  String get statToEnd => 'Do końca';

  @override
  String get statAverageSpeed => 'Średnia prędkość';

  @override
  String get statElapsed => 'Upłynęło';

  @override
  String get statTimeLeft => 'Pozostały czas';

  @override
  String get statArrives => 'Przyjazd';

  @override
  String get statTotalDistance => 'Łączny dystans';

  @override
  String get statTotal => 'Razem';

  @override
  String transitToGo(String value, String unit) {
    return 'Transport publiczny • pozostało $value $unit';
  }

  @override
  String atDestination(String destination) {
    return 'na $destination';
  }

  @override
  String get destination => 'Cel';

  @override
  String get settings => 'Ustawienia';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsNotSignedIn => 'Nie zalogowano';

  @override
  String get settingsSignInSubtitle =>
      'Zaloguj się, aby udostępnić swoją lokalizację na żywo';

  @override
  String get settingsSignedIn => 'Zalogowano';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get signedOut => 'Wylogowano';

  @override
  String get settingsDistanceUnits => 'Jednostki odległości';

  @override
  String get unitMetric => 'Metryczne';

  @override
  String get unitImperial => 'Imperialne';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get settingsSearchProvider => 'Dostawca wyszukiwania';

  @override
  String get settingsMapboxSubtitle => 'Mapbox Geocoding i Search Box';

  @override
  String get settingsMapboxNoToken =>
      'Wymaga tokenu dostępu — zamiast tego używany jest OpenStreetMap';

  @override
  String get settingsOsmSubtitle =>
      'Wyszukiwanie Photon i miejsca Overpass (bez konta)';

  @override
  String get settingsCamelusSubtitle =>
      'Photon, Overpass, Valhalla i transport przez camelus.app';

  @override
  String get settingsCamelusNoKey =>
      'Wymaga klucza API — zamiast tego używany jest OpenStreetMap';

  @override
  String get settingsNotifications => 'Powiadomienia';

  @override
  String get off => 'Wył.';

  @override
  String get settingsPushStatus => 'Status powiadomień';

  @override
  String get settingsPushNoBackend =>
      'Brak skonfigurowanego backendu powiadomień w tej kompilacji';

  @override
  String get settingsPushNotSupported => 'Nieobsługiwane na tej platformie';

  @override
  String get settingsPushRegisteredFirebase => 'Zarejestrowano przez Firebase';

  @override
  String get settingsPushPermissionDenied =>
      'Powiadomienia są wyłączone w ustawieniach systemowych';

  @override
  String get settingsPushWaitingServer =>
      'Zarejestrowano, oczekiwanie na serwer (Firebase)';

  @override
  String get settingsPushNotRegistered => 'Jeszcze nie zarejestrowano';

  @override
  String get settingsTripsToKeep => 'Trasy do zachowania';

  @override
  String get settingsTripsKeepSubtitle =>
      'Najstarsze zapisane trasy są usuwane automatycznie';

  @override
  String get settingsTripsRecordingOff =>
      'Zapisywanie wyłączone — nowe trasy nie są zapisywane';

  @override
  String get settingsDeveloper => 'Deweloper';

  @override
  String get settingsShowOsmTags => 'Pokaż wszystkie znaczniki OpenStreetMap';

  @override
  String get settingsShowOsmTagsSubtitle =>
      'Wyświetlaj każdy surowy znacznik OSM w szczegółach miejsca';

  @override
  String get settingsControlServer => 'Serwer sterowania (MCP)';

  @override
  String get settingsControlServerSubtitle =>
      'Agenci i narzędzia mogą sterować aplikacją przez Twoją sieć';

  @override
  String get settingsControlServerConnect => 'Szczegóły połączenia';

  @override
  String get settingsControlServerConnectSubtitle =>
      'Adres, token i sposób połączenia';

  @override
  String get settingsControlServerHelpTitle => 'Serwer sterowania';

  @override
  String settingsControlServerHelpIntro(int port, int mcpPort) {
    return 'Gdy włączony, aplikacja oferuje na portach $port i $mcpPort dwie rzeczy: kanał sterowania JSON-lines (dla mostu) oraz endpoint MCP przez HTTP. Wersja produkcyjna jest osiągalna w Twojej sieci lokalnej, a wersja programistyczna tylko na tym urządzeniu przez ADB.';
  }

  @override
  String get settingsControlServerHelpWarning =>
      'Każdy, kto może połączyć się z tymi portami, może sterować całą aplikacją i czytać jej dane. Włączaj serwer tylko w zaufanej sieci i wyłączaj go po zakończeniu.';

  @override
  String get settingsControlServerHelpDeviceAddress => 'Adres urządzenia';

  @override
  String get settingsControlServerHelpNoNetwork => 'Brak połączenia z siecią';

  @override
  String get settingsControlServerHelpMcpEndpoint => 'Endpoint MCP';

  @override
  String get settingsControlServerHelpControlPort => 'Port sterowania';

  @override
  String get settingsControlServerHelpToken => 'Token';

  @override
  String get settingsControlServerHelpTokenDev =>
      'Nie jest wymagany w kompilacjach deweloperskich';

  @override
  String get settingsControlServerHelpMcpClient =>
      'Dodaj do klienta MCP (HTTP)';

  @override
  String get settingsControlServerHelpBridge => 'Albo uruchom most przez sieć';

  @override
  String get settingsControlServerHelpAdb =>
      'Kompilacja deweloperska (przekierowanie portu ADB)';

  @override
  String get settingsControlServerCopy => 'Kopiuj';

  @override
  String get settingsControlServerCopied => 'Skopiowano do schowka';

  @override
  String get settingsAppUpdate => 'Aktualizacja aplikacji';

  @override
  String settingsVersionCode(int code) {
    return 'Kod wersji $code';
  }

  @override
  String settingsVersionName(String version, int code) {
    return '$version ($code)';
  }

  @override
  String get settingsInstallingUpdate => 'Instalowanie aktualizacji…';

  @override
  String get settingsInstallLatest => 'Zainstaluj teraz najnowszą wersję.';

  @override
  String settingsChangesMore(String first, int count) {
    return '$first  (+$count więcej)';
  }

  @override
  String settingsUpdateAvailable(String version) {
    return 'Dostępna aktualizacja — $version';
  }

  @override
  String get settingsUpdate => 'Aktualizuj';

  @override
  String get settingsUpdateCheckFailed =>
      'Nie udało się sprawdzić aktualizacji';

  @override
  String get settingsTryAgain => 'Spróbuj ponownie później.';

  @override
  String get settingsCheckingUpdates => 'Sprawdzanie aktualizacji…';

  @override
  String get settingsUpToDate => 'Masz najnowszą wersję';

  @override
  String get settingsCheckUpdates => 'Sprawdź aktualizacje';

  @override
  String get settingsData => 'Dane';

  @override
  String get settingsClearRecentSearches => 'Wyczyść ostatnie wyszukiwania';

  @override
  String get settingsRecentCleared => 'Wyczyszczono ostatnie wyszukiwania';

  @override
  String get settingsAbout => 'O OpenMaps';

  @override
  String get settingsOffline => 'Offline';

  @override
  String get settingsOfflineSubtitle =>
      'Wyszukiwanie i trasy wymagają połączenia';

  @override
  String get settingsLegal => 'Informacje prawne';

  @override
  String aboutVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get aboutMapData =>
      'Dane mapy © Mapbox i współtwórcy OpenStreetMap (ODbL). Wyszukiwanie przez Mapbox lub OpenStreetMap (Photon + Overpass). Trasy przez Valhalla, transport publiczny przez Transitous (transitous.org/sources) lub usługi mapowe Camelus.';

  @override
  String get aboutCamelus =>
      'Camelus Maps, otwarte dane mapowe z funkcjami społecznościowymi, stworzone do odkrywania.';

  @override
  String get unknown => 'Nieznana';

  @override
  String get installedVersion => 'Zainstalowana wersja';

  @override
  String get addStopMenu => 'Dodaj przystanek';

  @override
  String get openNow => 'Teraz otwarte';

  @override
  String get closingSoon => 'Wkrótce zamknięcie';

  @override
  String get openingSoon => 'Wkrótce otwarcie';

  @override
  String get closedNow => 'Teraz zamknięte';

  @override
  String closesAt(String time) {
    return 'Zamyka $time';
  }

  @override
  String opensAt(String time) {
    return 'Otwiera $time';
  }

  @override
  String get hoursNotListed => 'Godziny niepodane';

  @override
  String get addFriendTitle => 'Dodaj znajomego';

  @override
  String get addFriendTabMyCode => 'Mój kod';

  @override
  String get addFriendTabScan => 'Skanuj';

  @override
  String get addFriendSignInTitle => 'Zaloguj się, aby pokazać swój kod';

  @override
  String get addFriendSignInBody =>
      'Znajomi dodają Cię, skanując Twój klucz publiczny Nostr.';

  @override
  String get signInWithNostr => 'Zaloguj się przez Nostr';

  @override
  String get addFriendScanHint =>
      'Pozwól znajomemu zeskanować to, aby Cię dodać';

  @override
  String get addFriendPublicKeyLabel => 'TWÓJ KLUCZ PUBLICZNY';

  @override
  String get addFriendCopyKey => 'Kopiuj mój klucz publiczny';

  @override
  String get addFriendPublicKeyNotice =>
      'To jest Twój klucz publiczny — można go bezpiecznie udostępniać. Twój klucz prywatny nigdy nie opuszcza tego urządzenia.';

  @override
  String get addFriendPublicKeyCopied => 'Skopiowano klucz publiczny';

  @override
  String get addFriendCameraHint =>
      'Skieruj aparat na kod QR klucza publicznego Nostr (npub) znajomego lub wklej klucz poniżej.';

  @override
  String get addFriendKeyHint => 'npub lub klucz publiczny w zapisie hex';

  @override
  String get addFriendAddThis => 'Dodaj tego znajomego';

  @override
  String get addFriendErrorEmpty => 'Zeskanuj lub wklej klucz publiczny Nostr.';

  @override
  String get addFriendErrorInvalid =>
      'To nie jest klucz publiczny Nostr (npub… lub 64 znaki hex).';

  @override
  String get addFriendAdded => 'Dodano znajomego';

  @override
  String get addFriendCameraUnavailable => 'Aparat niedostępny';

  @override
  String get addFriendCameraUnavailableBody =>
      'To urządzenie nie ma działającego aparatu. Zamiast tego wklej npub poniżej.';

  @override
  String get editProfileTitle => 'Edytuj profil';

  @override
  String get saveProfile => 'Zapisz profil';

  @override
  String get profileSaved => 'Zapisano profil';

  @override
  String get couldNotLoadYourProfile => 'Nie udało się wczytać Twojego profilu';

  @override
  String get relaysTitle => 'Przekaźniki';

  @override
  String get relaysIntro =>
      'Przekaźniki to serwery przenoszące Twoją aktywność w Nostrze. Przekaźniki NIP-65 mogą służyć do skrzynki odbiorczej (odczyt), nadawczej (publikowanie) lub obu; przekaźniki DM odbierają Twoje zaszyfrowane wiadomości.';

  @override
  String get saveRelays => 'Zapisz przekaźniki';

  @override
  String get relaysSaved => 'Zapisano przekaźniki';

  @override
  String get couldNotLoadYourRelays =>
      'Nie udało się wczytać Twoich przekaźników';

  @override
  String get friendUpdatedJustNow => 'Zaktualizowano przed chwilą';

  @override
  String get friendNotSharing => 'Obecnie nie udostępnia';

  @override
  String friendDistanceAway(String distance) {
    return '$distance stąd';
  }

  @override
  String friendAboutMinWalk(int minutes) {
    return ' · około $minutes min pieszo';
  }

  @override
  String friendSharingUntil(String time) {
    return 'Udostępnia do $time';
  }

  @override
  String friendMinLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'pozostało $minutes min',
      many: 'pozostało $minutes min',
      few: 'pozostały $minutes min',
      one: 'pozostała 1 min',
    );
    return '$_temp0';
  }

  @override
  String friendMessageName(String name) {
    return 'Wiadomość do $name';
  }

  @override
  String get friendMessageHint =>
      'Wiadomości są wysyłane jako prywatne wiadomości bezpośrednie Nostr z szyfrowaniem end-to-end.';

  @override
  String get friendStoppedSharingTitle => 'Ten znajomy przestał udostępniać';

  @override
  String get friendStoppedSharingBody =>
      'Jego lokalizacja nie jest już widoczna.';

  @override
  String get friendLiveLocationCategory => 'Lokalizacja na żywo';

  @override
  String friendMessageSent(String name) {
    return 'Wysłano wiadomość do $name';
  }

  @override
  String get live => 'Na żywo';

  @override
  String get friendMessageFieldHint => 'Napisz wiadomość';

  @override
  String get cancel => 'Anuluj';

  @override
  String get send => 'Wyślij';

  @override
  String get manageFriendsTitle => 'Zarządzaj znajomymi';

  @override
  String get shareLiveLocation => 'Udostępnij lokalizację na żywo';

  @override
  String get friendsSignedOutTitle => 'Zobacz, gdzie są Twoi znajomi';

  @override
  String get friendsSignedOutBody =>
      'Zaloguj się przez Nostr, aby obserwować znajomych i udostępniać im swoją lokalizację na żywo.';

  @override
  String get couldNotLoadYourFriends =>
      'Nie udało się wczytać Twoich znajomych';

  @override
  String get friendsSectionLiveNow => 'TERAZ NA ŻYWO';

  @override
  String get friendsSectionAll => 'WSZYSCY ZNAJOMI';

  @override
  String get noFriendsYet => 'Brak znajomych';

  @override
  String get friendsEmptyBody =>
      'Dodaj osoby do listy \"znajomi\", aby udostępniać im swoją lokalizację na żywo.';

  @override
  String get addFriends => 'Dodaj znajomych';

  @override
  String get friendLabel => 'Znajomy';

  @override
  String friendsLiveDistance(String distance) {
    return 'Na żywo · $distance stąd';
  }

  @override
  String friendsNotSharingName(String name) {
    return '$name obecnie nie udostępnia';
  }

  @override
  String get following => 'Obserwowani';

  @override
  String get manageFriendsSignIn =>
      'Zaloguj się przez Nostr, aby zarządzać znajomymi.';

  @override
  String get manageFriendsEmptyBody =>
      'Dodaj osoby spośród obserwowanych lub zeskanuj ich kod QR npub. Tylko te osoby widzą Twoją lokalizację na żywo.';

  @override
  String get remove => 'Usuń';

  @override
  String manageFriendsRemoved(String name) {
    return 'Usunięto $name';
  }

  @override
  String manageFriendsRemoveConfirm(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get manageFriendsRemoveBody =>
      'Ta osoba nie będzie już widzieć Twojej lokalizacji na żywo.';

  @override
  String get couldNotLoadFollowing => 'Nie udało się wczytać obserwowanych';

  @override
  String get followingFilterHint => 'Filtruj obserwowane osoby';

  @override
  String get followingEmptyTitle => 'Nikogo jeszcze nie obserwujesz';

  @override
  String get followingNoMatches => 'Brak dopasowań';

  @override
  String get followingEmptyBody =>
      'Najpierw obserwuj osoby w Nostrze, potem dodaj je tutaj.';

  @override
  String get followingNoMatchesBody => 'Spróbuj innej nazwy lub klucza.';

  @override
  String get followingAdded => 'Dodano';

  @override
  String followingAddedName(String name) {
    return 'Dodano $name';
  }

  @override
  String get manageFriendsPrivacyNote =>
      'Tylko Ty widzisz tę listę. Jest przechowywana zaszyfrowana w Twoim zestawie Nostr, więc przekaźniki nigdy nie dowiedzą się, kim są Twoi znajomi.';

  @override
  String get profileRowSubtitle => 'Imię, opis i zdjęcie';

  @override
  String get profileRelaysSubtitle =>
      'Gdzie trafiają Twoje notatki i wiadomości';

  @override
  String get profileFriendsSubtitle =>
      'Zobacz, kto udostępnia, i udostępnij swoją lokalizację';

  @override
  String get profilePublicNotice =>
      'Twój profil i listy przekaźników są publiczne. Twoja lokalizacja na żywo jest szyfrowana end-to-end tylko dla wybranych znajomych — przekaźniki nie widzą Twoich współrzędnych, imienia ani tego, kim jesteś.';

  @override
  String get shareLiveTitle => 'Pozwól znajomym Cię znaleźć';

  @override
  String get shareLiveSubtitle => 'Ty decydujesz, kto to widzi i jak długo.';

  @override
  String get shareLiveWithLabel => 'UDOSTĘPNIJ DLA';

  @override
  String get shareLiveDurationLabel => 'JAK DŁUGO?';

  @override
  String shareLiveStopAt(String time) {
    return 'Udostępnianie zakończy się automatycznie o $time.';
  }

  @override
  String get shareLiveStop => 'Zakończ udostępnianie';

  @override
  String get shareLiveNoneSelected => 'Nikogo nie wybrano';

  @override
  String shareLiveSelectedCount(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get shareLiveSelectFriends => 'Wybierz znajomych do udostępnienia';

  @override
  String shareLiveWithFriends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Udostępnij na żywo $count znajomego',
      many: 'Udostępnij na żywo $count znajomym',
      few: 'Udostępnij na żywo $count znajomym',
      one: 'Udostępnij na żywo 1 znajomemu',
    );
    return '$_temp0';
  }

  @override
  String get checkConnection => 'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get shareLiveNoFriendsBody =>
      'Dodaj osoby do listy znajomych, aby udostępniać im swoją lokalizację.';

  @override
  String get shareLiveSharingWithYou => 'Udostępnia Ci na żywo';

  @override
  String get shareLiveNobodyYet => 'Jeszcze nikt';

  @override
  String shareLiveOnlyName(String name) {
    return 'Tylko $name';
  }

  @override
  String shareLiveNameAnd(String first, String second) {
    return '$first i $second';
  }

  @override
  String shareLiveOnlyMore(String names, int count) {
    return 'Tylko $names i $count więcej';
  }

  @override
  String shareLiveWhoCanSee(String who) {
    return '$who widzi Twoją lokalizację';
  }

  @override
  String get shareLivePrivacyNote =>
      'Udostępnianie jest szyfrowane end-to-end dla każdego znajomego, a Twoja lista znajomych jest prywatna. Kto nie został wybrany, tego nie zobaczy.';

  @override
  String get shareLiveSignInTitle => 'Zaloguj się, aby udostępnić lokalizację';

  @override
  String get shareLiveSignInBody =>
      'Lokalizacja na żywo jest udostępniana znajomym przez Nostr, szyfrowana dla każdego z osobna.';

  @override
  String get shareLiveStarted => 'Udostępniasz swoją lokalizację na żywo';

  @override
  String get pushLiveShareSharing => 'udostępnia Ci swoją lokalizację';

  @override
  String get signIn => 'Zaloguj się';

  @override
  String get signInFailedDefault =>
      'Nie udało się zalogować. Spróbuj ponownie.';

  @override
  String get signInTitle => 'Zaloguj się do Nostra';

  @override
  String get signInBody =>
      'Tożsamość Nostr pozwala udostępniać znajomym lokalizację na żywo, szyfrowaną dla każdego z osobna.';

  @override
  String get signInSignerAppLabel => 'APLIKACJA PODPISUJĄCA';

  @override
  String get signInWithSignerApp => 'Zaloguj się aplikacją podpisującą';

  @override
  String get signInSignerAppHint =>
      'Zatwierdza prośbę o zalogowanie w zainstalowanej aplikacji podpisującej Nostr (na przykład Amber) — Twój klucz nigdy nie trafia do Maps.';

  @override
  String get signInBunkerLabel => 'BUNKER';

  @override
  String get signInWithBunker => 'Połącz przez bunkier';

  @override
  String get signInPrivateKeyLabel => 'KLUCZ PRYWATNY';

  @override
  String get signInPrivateKeyHint => 'nsec… lub 64-znakowy klucz hex';

  @override
  String get signInWithPrivateKey => 'Zaloguj się kluczem prywatnym';

  @override
  String get signInPrivateKeyNotice =>
      'Twój klucz prywatny nigdy nie opuszcza tego urządzenia. Wklejaj go tylko do zaufanych aplikacji.';

  @override
  String get signInNewTitle => 'Nowy w Nostrze?';

  @override
  String get signInNewBody =>
      'Utwórz nową tożsamość — wygenerujemy klucze i przeprowadzimy Cię przez profil i przekaźniki.';

  @override
  String get signInCreateIdentity => 'Utwórz nową tożsamość';

  @override
  String get signInApproveTitle => 'Zatwierdź połączenie';

  @override
  String get signInOpenLink => 'Otwórz link';

  @override
  String get signUpTitle => 'Utwórz swoją tożsamość';

  @override
  String signUpStep(int step) {
    return 'Krok $step z 3';
  }

  @override
  String get signUpCreateFailed =>
      'Nie udało się utworzyć tożsamości. Spróbuj ponownie.';

  @override
  String get signUpIdentityTitle => 'Utwórz nową tożsamość Nostr';

  @override
  String get signUpIdentityBody =>
      'Generujemy parę kluczy na tym urządzeniu. Twój klucz publiczny pozwala innym Cię znaleźć; kluczem prywatnym (nsec) się logujesz — nikt inny nie powinien go nigdy zobaczyć.';

  @override
  String get signUpCreateMyIdentity => 'Utwórz moją tożsamość';

  @override
  String get signUpSaveKeyTitle => 'Zapisz swój klucz prywatny';

  @override
  String get signUpSaveKeyBody =>
      'Pokazujemy go tylko ten jeden raz. Przechowuj go w bezpiecznym miejscu — mając go, każdy może przejąć Twoją tożsamość, a bez niego nie zalogujesz się ponownie.';

  @override
  String get signUpSavedKeyContinue => 'Zapisałem klucz — kontynuuj';

  @override
  String get signUpProfileTitle => 'Twój profil';

  @override
  String get signUpProfileBody =>
      'Dodaj imię, krótki opis i zdjęcie, aby znajomi Cię rozpoznali. Wszystko to możesz później zmienić.';

  @override
  String get signUpSaveAndContinue => 'Zapisz i kontynuuj';

  @override
  String get signUpSkip => 'Na razie pomiń';

  @override
  String get signUpRelaysTitle => 'Twoje przekaźniki';

  @override
  String get signUpRelaysBody =>
      'Przekaźniki to serwery przenoszące Twoje notatki i wiadomości. Dla obu list wpisaliśmy dobre ustawienia domyślne; zmień je w dowolnej chwili.';

  @override
  String get signUpFinish => 'Zakończ';

  @override
  String get signUpSetUpLater => 'Skonfiguruj później';

  @override
  String get signUpDoneTitle => 'Wszystko gotowe';

  @override
  String get signUpDoneBody =>
      'Twoja tożsamość jest gotowa. Znajdź znajomych, udostępnij lokalizację na żywo i odkrywaj mapę.';

  @override
  String get signUpGoToProfile => 'Przejdź do mojego profilu';

  @override
  String get signUpPrivateKeyTitle => 'Klucz prywatny (nsec)';

  @override
  String get signUpHidePrivateKey => 'Ukryj klucz prywatny';

  @override
  String get signUpShowPrivateKey => 'Pokaż klucz prywatny';

  @override
  String get signUpCopyKey => 'Kopiuj klucz';

  @override
  String get signUpPrivateKeyCopied => 'Skopiowano klucz prywatny';

  @override
  String friendsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znajomego na żywo',
      many: '$count znajomych na żywo',
      few: '$count znajomych na żywo',
      one: '1 znajomy na żywo',
    );
    return '$_temp0';
  }

  @override
  String get friendsNoOneSharing => 'Żaden znajomy teraz nie udostępnia';

  @override
  String liveShareFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znajomego',
      many: '$count znajomych',
      few: '$count znajomych',
      one: '1 znajomy',
    );
    return '$_temp0';
  }

  @override
  String liveShareVisibleTo(String friends, String time, String left) {
    return 'Widoczne dla $friends do $time (pozostało $left)';
  }

  @override
  String get liveShareChooseSubtitle => 'Wybierz, kto to widzi i jak długo.';

  @override
  String get liveShareActiveTitle => 'Udostępniasz swoją lokalizację na żywo';

  @override
  String get liveShareOffTitle => 'Twoja lokalizacja na żywo jest wyłączona';

  @override
  String get liveShareStop => 'Zatrzymaj';

  @override
  String get liveShareShareLive => 'Udostępnij na żywo';

  @override
  String get couldNotReadImage => 'Nie udało się odczytać tego obrazu';

  @override
  String get imageFormatNotSupported =>
      'Ten format obrazu nie jest obsługiwany';

  @override
  String get couldNotOpenPhotoPicker => 'Nie udało się otworzyć wyboru zdjęć';

  @override
  String get avatarDragToMove =>
      'Przeciągnij, aby przesunąć; suń, aby przybliżyć';

  @override
  String get avatarTapToChange => 'Dotknij zdjęcia, aby je zmienić';

  @override
  String get avatarAddPicture => 'Dodaj zdjęcie profilowe';

  @override
  String get avatarOpening => 'Otwieranie…';

  @override
  String get avatarChangePhoto => 'Zmień zdjęcie';

  @override
  String get avatarChoosePhoto => 'Wybierz zdjęcie';

  @override
  String get couldNotReadImageRetry =>
      'Nie udało się odczytać tego obrazu. Spróbuj innego.';

  @override
  String get couldNotSaveProfile =>
      'Nie udało się zapisać profilu. Spróbuj ponownie.';

  @override
  String get profileNameLabel => 'Imię';

  @override
  String get profileNameHint => 'Twoje imię';

  @override
  String get profileBioLabel => 'Opis';

  @override
  String get profileBioHint => 'Kilka słów o Tobie';

  @override
  String get profileFormPublicNotice =>
      'Twoje imię, opis i zdjęcie są publiczne. Każdy może je zobaczyć, a inne aplikacje mogą je skopiować — nie umieszczaj tu niczego prywatnego.';

  @override
  String get qrNoCode => 'Nie ma jeszcze kodu do pokazania';

  @override
  String get relaysKeepOne => 'Zachowaj co najmniej jeden przekaźnik.';

  @override
  String get couldNotSaveRelays =>
      'Nie udało się zapisać przekaźników. Spróbuj ponownie.';

  @override
  String get relaysNip65Title => 'Przekaźniki NIP-65';

  @override
  String get relaysNip65Body =>
      'Gdzie publikujesz i czytasz notatki. Oznacz każdy jako skrzynkę odbiorczą (odczyt), nadawczą (publikowanie) lub obie.';

  @override
  String get relayMarkerBoth => 'Obie';

  @override
  String get relayMarkerInbox => 'Odbiorcza';

  @override
  String get relayMarkerOutbox => 'Nadawcza';

  @override
  String get relaysDmTitle => 'Przekaźniki wiadomości bezpośrednich';

  @override
  String get relaysDmBody =>
      'Gdzie znajomi wysyłają Ci zaszyfrowane (NIP-17) wiadomości i lokalizacje na żywo.';

  @override
  String get relaysPublicNotice =>
      'Twoje listy przekaźników są publiczne. Każdy widzi, których przekaźników używasz — to normalne i tak odnajduje Cię sieć.';

  @override
  String get relayErrorEnter => 'Wpisz adres URL przekaźnika.';

  @override
  String get relayErrorScheme =>
      'Adres URL przekaźnika zaczyna się od wss:// lub ws://';

  @override
  String get relayErrorInvalid =>
      'To nie wygląda na prawidłowy adres URL przekaźnika.';

  @override
  String get removeRelay => 'Usuń przekaźnik';

  @override
  String get couldNotLoadReviews => 'Nie udało się wczytać opinii';

  @override
  String get noReviewsYet => 'Brak opinii';

  @override
  String get beFirstToReview => 'Bądź pierwszy i napisz opinię';

  @override
  String get noFriendReviewsYet => 'Brak opinii od znajomych';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opinii',
      many: '$count opinii',
      few: '$count opinie',
      one: '1 opinia',
    );
    return '$_temp0';
  }

  @override
  String reviewAverageLabel(String stars, String count) {
    return 'Średnia ocen $stars · $count';
  }

  @override
  String get friendReviewsShowing => 'Wyświetlane opinie znajomych';

  @override
  String get friendReviewsRecommended => 'Polecane przez znajomych';

  @override
  String friendsReviewedPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znajomego oceniło to miejsce',
      many: '$count znajomych oceniło to miejsce',
      few: '$count znajomych oceniło to miejsce',
      one: '1 znajomy ocenił to miejsce',
    );
    return '$_temp0';
  }

  @override
  String get helpful => 'Pomocne';

  @override
  String get shareReview => 'Udostępnij opinię';

  @override
  String get reviewOptions => 'Opcje opinii';

  @override
  String get reviewReported => 'Dziękujemy — ta opinia została zgłoszona';

  @override
  String get editReview => 'Edytuj opinię';

  @override
  String get report => 'Zgłoś';

  @override
  String reviewedByShort(String name) {
    return '$name ocenił to miejsce';
  }

  @override
  String get reviewCopied => 'Skopiowano opinię';

  @override
  String get reviewPublished => 'Opinia opublikowana';

  @override
  String get reviewEditAnytime =>
      'Możesz edytować swoją opinię w dowolnym momencie.';

  @override
  String get reviewHowWasVisit => 'Jak minęła Twoja wizyta?';

  @override
  String reviewOutOfFive(int stars) {
    return '$stars z 5';
  }

  @override
  String get reviewPricePerPerson => 'Cena za osobę';

  @override
  String get reviewYourReview => 'Twoja opinia';

  @override
  String get reviewPlaceholder =>
      'Podziel się szczegółami własnych wrażeń z tego miejsca';

  @override
  String get reviewAddPhotos => 'Dodaj zdjęcia';

  @override
  String get reviewRemovePhoto => 'Usuń zdjęcie';

  @override
  String get reviewVisibilityFriends => 'Udostępnij znajomym';

  @override
  String get reviewVisibilityPublic => 'Opinia publiczna';

  @override
  String get reviewVisibilityFriendsBody =>
      'Tylko Twoi znajomi widzą tę opinię.';

  @override
  String get reviewVisibilityPublicBody => 'Każdy może zobaczyć tę opinię.';

  @override
  String get reviewChoosePrice => 'Wybierz przedział cenowy, aby opublikować.';

  @override
  String get reviewFriendsUnavailable =>
      'Opinie tylko dla znajomych nie są jeszcze dostępne.';

  @override
  String get reviewPublish => 'Opublikuj opinię';

  @override
  String get couldNotReadPhoto => 'Nie udało się odczytać tego zdjęcia';

  @override
  String get reviewRatingPoor => 'Słabo';

  @override
  String get reviewRatingFair => 'Przeciętnie';

  @override
  String get reviewRatingGood => 'Dobrze';

  @override
  String get reviewRatingGreat => 'Bardzo dobrze';

  @override
  String get reviewRatingExcellent => 'Doskonale';

  @override
  String get feedbackThanks => 'Dziękujemy! Twoja opinia została wysłana.';

  @override
  String get feedbackSend => 'Wyślij opinię';

  @override
  String get feedbackIntro =>
      'Twój raport trafia bezpośrednio do zespołu OpenMaps, szyfrowany end-to-end. Opisz swój problem i dodaj historię użytkownika.\n\n';

  @override
  String get feedbackExamplePrefix => 'Przykładowa historia użytkownika: ';

  @override
  String get feedbackExampleAsA => '„Jako ';

  @override
  String get feedbackExampleUser => 'użytkownik';

  @override
  String get feedbackExampleWant => ', chcę móc ';

  @override
  String get feedbackExampleSeeLocation =>
      'zobaczyć swoją lokalizację na mapie';

  @override
  String get feedbackExampleSoThat => ' aby móc ';

  @override
  String get feedbackExampleNavigate => 'łatwo nawigować';

  @override
  String get feedbackExampleEnd => '.”';

  @override
  String get feedbackHint =>
      'Co się stało?\nCzego oczekiwałeś?\nHistoria użytkownika';

  @override
  String get feedbackNotConfigured =>
      'Opinia nie jest skonfigurowana w tej kompilacji — nie ustawiono klucza odbiorcy.';

  @override
  String get feedbackAnonymous =>
      'Nie jesteś zalogowany, więc ten raport jest wysyłany z anonimowej tożsamości.';

  @override
  String get feedbackSending => 'Wysyłanie…';

  @override
  String get feedbackScreenshot => 'Zrzut ekranu';

  @override
  String get sendAlphaFeedback => 'Wyślij opinię o wersji alpha';

  @override
  String get tripDetailTitle => 'Trasa';

  @override
  String get tripDuration => 'Czas trwania';

  @override
  String get tripRecordedPoints => 'Zarejestrowane punkty';

  @override
  String get tripExportGpx => 'Eksportuj GPX';

  @override
  String get tripDelete => 'Usuń trasę';

  @override
  String tripGpxExported(String path) {
    return 'Wyeksportowano GPX do $path';
  }

  @override
  String get tripGpxClipboardFallback =>
      'Zapisano w schowku (eksport do pliku niedostępny)';

  @override
  String get tripGpxCopied => 'Skopiowano GPX do schowka';

  @override
  String get tripMissing => 'Ta trasa nie jest już dostępna';

  @override
  String get tripsEmptyRecordingOff =>
      'Nie zarejestrowano jeszcze tras. Włącz rejestrowanie, aby zapisywać pokonywane trasy.';

  @override
  String get tripsEmpty =>
      'Brak tras. Rozpocznij nawigację, a Twoja trasa zostanie tu zapisana.';

  @override
  String get tripsRecordingOffTitle => 'Rejestrowanie tras jest wyłączone';

  @override
  String get tripsRecordingOffBody =>
      'Nowe trasy nie są zapisywane. Włącz ponownie rejestrowanie, aby zachować pokonywane trasy.';

  @override
  String get tripsRecordingEnable => 'Włącz rejestrowanie tras';

  @override
  String get updateAvailableTitle => 'Dostępna aktualizacja';

  @override
  String updateReadyBody(String version) {
    return 'OpenMaps $version jest gotowe do instalacji';
  }

  @override
  String get updateRequired => 'Wymagane';

  @override
  String get updateWhatsNew => 'Co nowego';

  @override
  String get updateDownloading => 'Pobieranie aktualizacji…';

  @override
  String get updateLater => 'Później';

  @override
  String get updateInstalling => 'Instalowanie…';

  @override
  String get resetToDefaults => 'Przywróć ustawienia domyślne';

  @override
  String get cycleOptionBike => 'Rower';

  @override
  String get cycleOptionType => 'Typ';

  @override
  String get cycleOptionHills => 'Wzgórza';

  @override
  String get weightAvoid => 'Unikaj';

  @override
  String get weightPrefer => 'Preferuj';

  @override
  String get cycleOptionAvoidBadSurfaces => 'Unikaj złych nawierzchni';

  @override
  String get cycleOptionRoads => 'Drogi';

  @override
  String get weightPaths => 'Ścieżki';

  @override
  String get cycleOptionSpeed => 'Prędkość';

  @override
  String get cycleOptionAvoidEdges => 'Unikaj dróg bez przejazdu';

  @override
  String get cycleOptionAvoidEdgesSubtitle => 'Pomijaj drogi bez przejazdu';

  @override
  String get walkOptionWalking => 'Pieszo';

  @override
  String get walkOptionSpeed => 'Prędkość marszu';

  @override
  String get walkOptionLit => 'Korzystaj z oświetlonych ulic';

  @override
  String get walkOptionHills => 'Korzystaj ze wzgórz';

  @override
  String get walkOptionMaxHiking => 'Maksymalna trudność wędrówki';

  @override
  String get walkOptionPedestrianType => 'Typ pieszego';

  @override
  String get walkTooltipSpeed =>
      'Ustala czas dojazdu, a nie trasę. Domyślnie 5,1 km/h; wózek 4,0.';

  @override
  String get walkTooltipLit =>
      'Preferencja po zmroku. 0 ignoruje oświetlenie; 1 unika nieoświetlonych ulic.';

  @override
  String get walkTooltipHills =>
      'Preferencja wzniesień. 0 unika wzgórz; 1 wybiera krótszą pagórkowatą drogę.';

  @override
  String get walkTooltipHiking =>
      'Najtrudniejszy dozwolony stopień szlaku OSM (sac_scale 0–6); 5 = wymagająca wędrówka.';

  @override
  String get walkTooltipType =>
      'Profil trasy: pieszy, wózek inwalidzki (bez schodów, wolniej) lub niewidomy (dodatkowe wskazówki na przejściach).';

  @override
  String walkWillingness(String value) {
    return '$value gotowości';
  }

  @override
  String walkDifficulty(String value) {
    return '$value trudności';
  }

  @override
  String minutesEarly(int minutes) {
    return '$minutes min wcześniej';
  }

  @override
  String minutesLate(int minutes) {
    return '$minutes min opóźnienia';
  }

  @override
  String get transitCancelled => 'Odwołany';

  @override
  String get transitOnTime => 'Punktualnie';

  @override
  String get transitScheduled => 'Zgodnie z rozkładem';

  @override
  String get transitNow => 'teraz';

  @override
  String transitMinAgo(int minutes) {
    return '$minutes min temu';
  }

  @override
  String transitInMin(int minutes) {
    return 'za $minutes min';
  }

  @override
  String get transitLeaveNow => 'Wyjedź teraz';

  @override
  String get transitDepartAt => 'Wyjazd o';

  @override
  String get transitArriveBy => 'Przyjazd do';

  @override
  String get transitChooseTime => 'Wybierz godzinę';

  @override
  String get transitPreviousMonth => 'Poprzedni miesiąc';

  @override
  String get transitNextMonth => 'Następny miesiąc';

  @override
  String get transitSet => 'Ustaw';

  @override
  String get transitTime => 'Godzina';

  @override
  String get transitEarlier => 'Wcześniej';

  @override
  String get transitLater => 'Później';

  @override
  String get transitPrefer => 'Preferuj';

  @override
  String get transitRoute => 'Trasa';

  @override
  String get transitFewerTransfers => 'Mniej przesiadek';

  @override
  String get transitLessWalking => 'Mniej chodzenia';

  @override
  String get transitBikeToStop => 'Rowerem do przystanku';

  @override
  String get transitBikeFromStop => 'Rowerem od przystanku';

  @override
  String get transitMaxBikeToStop => 'Maks. czas rowerem do przystanku';

  @override
  String get transitMaxBikeFromStop => 'Maks. czas rowerem od przystanku';

  @override
  String get transitMaxBikeBody =>
      'Najdłuższy czas jazdy rowerem do lub od przystanku. Dłuższy pozwala planerowi wybrać dalszy przystanek.';

  @override
  String get transitUpTo => 'Do';

  @override
  String transitMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get transitLessTime => 'Mniej czasu';

  @override
  String get transitMoreTime => 'Więcej czasu';

  @override
  String get couldNotFindJourney => 'Nie udało się znaleźć połączenia';

  @override
  String get noJourneysFound => 'Nie znaleziono połączeń dla tej godziny.';

  @override
  String transitDeparturesFrom(String stop) {
    return 'Z $stop';
  }

  @override
  String get couldNotLoadDepartures => 'Nie udało się wczytać odjazdów';

  @override
  String get noMoreDepartures => 'Brak kolejnych odjazdów dziś';

  @override
  String get transitDeparting => 'Odjeżdża';

  @override
  String transitDeparts(String time) {
    return 'Odjazd $time';
  }

  @override
  String transitWait(String duration) {
    return 'Czekaj $duration';
  }

  @override
  String transitToHeadsign(String headsign) {
    return 'do $headsign';
  }

  @override
  String transitStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przystanku',
      many: '$count przystanków',
      few: '$count przystanki',
      one: '1 przystanek',
    );
    return '$_temp0';
  }

  @override
  String get transitCurrentPosition => 'Aktualna pozycja';

  @override
  String platformTrack(String track) {
    return 'Peron $track';
  }

  @override
  String transitToDestination(String destination) {
    return 'do $destination';
  }

  @override
  String get noDeparturesForStop =>
      'Nie znaleziono odjazdów dla tego przystanku';

  @override
  String get earlierDepartures => 'Wcześniejsze odjazdy';

  @override
  String get laterDepartures => 'Późniejsze odjazdy';

  @override
  String get backToDepartures => 'Powrót do odjazdów';

  @override
  String get couldNotLoadTrain => 'Nie udało się wczytać pociągu';

  @override
  String get transitMonthJanuary => 'styczeń';

  @override
  String get transitMonthFebruary => 'luty';

  @override
  String get transitMonthMarch => 'marzec';

  @override
  String get transitMonthApril => 'kwiecień';

  @override
  String get transitMonthMay => 'maj';

  @override
  String get transitMonthJune => 'czerwiec';

  @override
  String get transitMonthJuly => 'lipiec';

  @override
  String get transitMonthAugust => 'sierpień';

  @override
  String get transitMonthSeptember => 'wrzesień';

  @override
  String get transitMonthOctober => 'październik';

  @override
  String get transitMonthNovember => 'listopad';

  @override
  String get transitMonthDecember => 'grudzień';

  @override
  String get transitWeekdayMon => 'Pn';

  @override
  String get transitWeekdayTue => 'Wt';

  @override
  String get transitWeekdayWed => 'Śr';

  @override
  String get transitWeekdayThu => 'Cz';

  @override
  String get transitWeekdayFri => 'Pt';

  @override
  String get transitWeekdaySat => 'So';

  @override
  String get transitWeekdaySun => 'Nd';

  @override
  String get placeOpeningHours => 'Godziny otwarcia';

  @override
  String get placeEveryDay => 'Codziennie';

  @override
  String get placeOpen24Hours => 'Otwarte 24 godziny';

  @override
  String get photosEmpty => 'Brak zdjęć';

  @override
  String get photoFromOsm => 'Zdjęcie z OpenStreetMap';

  @override
  String get photoUnavailable => 'Zdjęcie niedostępne';

  @override
  String osmTagsTitle(int count) {
    return 'Tagi OpenStreetMap ($count)';
  }

  @override
  String get paymentSection => 'Płatność';

  @override
  String get paymentNotListed => 'Metody płatności nie są podane';

  @override
  String paymentNotAccepted(String methods) {
    return 'Nieakceptowane: $methods';
  }

  @override
  String get paymentCards => 'Karty';

  @override
  String get paymentCreditCards => 'Karty kredytowe';

  @override
  String get paymentDebitCards => 'Karty debetowe';

  @override
  String paymentOnly(String name) {
    return '$name (tylko)';
  }

  @override
  String get catBar => 'Bary';

  @override
  String get catBiergarten => 'Ogródek piwny';

  @override
  String get catCafe => 'Kawiarnie';

  @override
  String get catFastFood => 'Fast food';

  @override
  String get catFoodCourt => 'Food court';

  @override
  String get catIceCream => 'Lody';

  @override
  String get catPub => 'Puby';

  @override
  String get catRestaurant => 'Restauracje';

  @override
  String get catBicycleParking => 'Parkingi rowerowe';

  @override
  String get catBicycleRepairStation => 'Stacje naprawy rowerów';

  @override
  String get catBicycleRental => 'Wypożyczalnie rowerów';

  @override
  String get catBicycleWash => 'Myjnie rowerowe';

  @override
  String get catBoatRental => 'Wypożyczalnie łodzi';

  @override
  String get catBoatSharing => 'Współdzielenie łodzi';

  @override
  String get catBoatStorage => 'Przechowalnie łodzi';

  @override
  String get catBusStation => 'Dworce autobusowe';

  @override
  String get catCarRental => 'Wypożyczalnie samochodów';

  @override
  String get catCarSharing => 'Współdzielenie samochodów';

  @override
  String get catCarWash => 'Myjnie samochodowe';

  @override
  String get catChargingStation => 'Stacje ładowania';

  @override
  String get catCompressedAir => 'Sprężone powietrze';

  @override
  String get catDriverTraining => 'Nauka jazdy';

  @override
  String get catFerryTerminal => 'Terminale promowe';

  @override
  String get catFuel => 'Stacje paliw';

  @override
  String get catGritBin => 'Pojemniki na piasek';

  @override
  String get catMotorcycleParking => 'Parkingi motocyklowe';

  @override
  String get catParking => 'Parkingi';

  @override
  String get catParkingEntrance => 'Wjazdy na parking';

  @override
  String get catParkingSpace => 'Miejsca parkingowe';

  @override
  String get catTaxi => 'Taksówki';

  @override
  String get catVehicleInspection => 'Stacje kontroli pojazdów';

  @override
  String get catWeighbridge => 'Wagi samochodowe';

  @override
  String get catBbq => 'Miejsca na grilla';

  @override
  String get catBench => 'Ławki';

  @override
  String get catCheckIn => 'Odprawa';

  @override
  String get catDogToilet => 'Toalety dla psów';

  @override
  String get catDressingRoom => 'Przebieralnie';

  @override
  String get catDrinkingWater => 'Źródełka wody pitnej';

  @override
  String get catGiveBox => 'Skrzynki podarunkowe';

  @override
  String get catLounge => 'Poczekalnie';

  @override
  String get catMailroom => 'Rozdzielnie poczty';

  @override
  String get catParcelLocker => 'Paczkomaty';

  @override
  String get catShelter => 'Schronienia';

  @override
  String get catShower => 'Prysznice';

  @override
  String get catTelephone => 'Telefony';

  @override
  String get catToilets => 'Toalety';

  @override
  String get catWaterPoint => 'Punkty wody';

  @override
  String get catWateringPlace => 'Poidła';

  @override
  String get catGrocery => 'Sklepy spożywcze';

  @override
  String get catPark => 'Parki';

  @override
  String get catHotel => 'Hotele';

  @override
  String get catCollege => 'Kolegia';

  @override
  String get catDancingSchool => 'Szkoły tańca';

  @override
  String get catDrivingSchool => 'Szkoły jazdy';

  @override
  String get catFirstAidSchool => 'Szkoły pierwszej pomocy';

  @override
  String get catKindergarten => 'Przedszkola';

  @override
  String get catLanguageSchool => 'Szkoły językowe';

  @override
  String get catLibrary => 'Biblioteki';

  @override
  String get catMusicSchool => 'Szkoły muzyczne';

  @override
  String get catResearchInstitute => 'Instytuty badawcze';

  @override
  String get catSchool => 'Szkoły';

  @override
  String get catSurfSchool => 'Szkoły surfingu';

  @override
  String get catToyLibrary => 'Wypożyczalnie zabawek';

  @override
  String get catTrafficPark => 'Miasteczka ruchu drogowego';

  @override
  String get catTraining => 'Szkolenia';

  @override
  String get catUniversity => 'Uniwersytety';

  @override
  String get catClinic => 'Przychodnie';

  @override
  String get catDentist => 'Dentyści';

  @override
  String get catDoctors => 'Lekarze';

  @override
  String get catHospital => 'Szpitale';

  @override
  String get catNursingHome => 'Domy opieki';

  @override
  String get catPharmacy => 'Apteki';

  @override
  String get catSocialFacility => 'Placówki socjalne';

  @override
  String get catVeterinary => 'Weterynarze';

  @override
  String get catAtm => 'Bankomaty';

  @override
  String get catBank => 'Banki';

  @override
  String get catBureauDeChange => 'Kantory';

  @override
  String get catMoneyTransfer => 'Przelewy pieniężne';

  @override
  String get catPaymentCentre => 'Punkty płatności';

  @override
  String get catPaymentTerminal => 'Terminale płatnicze';

  @override
  String get catArtsCentre => 'Centra sztuki';

  @override
  String get catCasino => 'Kasyna';

  @override
  String get catCinema => 'Kina';

  @override
  String get catCommunityCentre => 'Centra społeczności';

  @override
  String get catConferenceCentre => 'Centra konferencyjne';

  @override
  String get catEventsVenue => 'Miejsca wydarzeń';

  @override
  String get catExhibitionCentre => 'Centra wystawowe';

  @override
  String get catFountain => 'Fontanny';

  @override
  String get catGambling => 'Hazard';

  @override
  String get catMusicVenue => 'Kluby muzyczne';

  @override
  String get catNightclub => 'Kluby nocne';

  @override
  String get catPlanetarium => 'Planetaria';

  @override
  String get catPublicBookcase => 'Publiczne regały z książkami';

  @override
  String get catSocialCentre => 'Centra socjalne';

  @override
  String get catStage => 'Sceny';

  @override
  String get catStudio => 'Studia';

  @override
  String get catTheatre => 'Teatry';

  @override
  String get catCourthouse => 'Sądy';

  @override
  String get catFireStation => 'Straże pożarne';

  @override
  String get catPolice => 'Policja';

  @override
  String get catPostBox => 'Skrzynki pocztowe';

  @override
  String get catPostDepot => 'Sortownie poczty';

  @override
  String get catPostOffice => 'Poczty';

  @override
  String get catPrison => 'Więzienia';

  @override
  String get catRangerStation => 'Posterunki straży';

  @override
  String get catTownhall => 'Ratusze';

  @override
  String get catRecycling => 'Recykling';

  @override
  String get catSanitaryDumpStation => 'Punkty zrzutu';

  @override
  String get catWasteBasket => 'Kosze na śmieci';

  @override
  String get catWasteDisposal => 'Utylizacja odpadów';

  @override
  String get catWasteTransferStation => 'Stacje przeładunku odpadów';

  @override
  String get catAnimalBoarding => 'Hotele dla zwierząt';

  @override
  String get catAnimalShelter => 'Schroniska dla zwierząt';

  @override
  String get catAnimalTraining => 'Szkolenie zwierząt';

  @override
  String get catBakingOven => 'Piece do wypieku';

  @override
  String get catClock => 'Zegary';

  @override
  String get catCrematorium => 'Krematoria';

  @override
  String get catDiveCentre => 'Centra nurkowe';

  @override
  String get catFuneralHall => 'Domy pogrzebowe';

  @override
  String get catGraveYard => 'Cmentarze';

  @override
  String get catHuntingStand => 'Ambony myśliwskie';

  @override
  String get catHydrant => 'Hydranty';

  @override
  String get catInternetCafe => 'Kafejki internetowe';

  @override
  String get catKitchen => 'Kuchnie';

  @override
  String get catKneippWaterCure => 'Miejsca hydroterapii Kneippa';

  @override
  String get catLounger => 'Leżaki';

  @override
  String get catMarketplace => 'Targowiska';

  @override
  String get catMonastery => 'Klasztory';

  @override
  String get catMortuary => 'Kostnice';

  @override
  String get catPhotoBooth => 'Budki fotograficzne';

  @override
  String get catPlaceOfWorship => 'Miejsca kultu';

  @override
  String get catPublicBath => 'Łaźnie publiczne';

  @override
  String get catVendingMachine => 'Automaty';

  @override
  String get catGroupSustenance => 'Gastronomia';

  @override
  String get catGroupEducation => 'Edukacja';

  @override
  String get catGroupTransportation => 'Transport';

  @override
  String get catGroupFinancial => 'Finanse';

  @override
  String get catGroupHealthcare => 'Zdrowie';

  @override
  String get catGroupEntertainmentCulture => 'Rozrywka i kultura';

  @override
  String get catGroupPublicService => 'Usługi publiczne';

  @override
  String get catGroupFacilities => 'Udogodnienia';

  @override
  String get catGroupWasteManagement => 'Gospodarka odpadami';

  @override
  String get catGroupOtherAmenities => 'Inne udogodnienia';

  @override
  String get catGroupShopsLeisure => 'Sklepy i wypoczynek';

  @override
  String get transitModeBike => 'Rower';

  @override
  String get transitModeCar => 'Samochód';

  @override
  String get transitModeBus => 'Autobus';

  @override
  String get transitModeCoach => 'Autokar';

  @override
  String get transitModeTrolleybus => 'Trolejbus';

  @override
  String get transitModeTram => 'Tramwaj';

  @override
  String get transitModeSubway => 'Metro';

  @override
  String get transitModeTrain => 'Pociąg';

  @override
  String get transitModeRegionalTrain => 'Pociąg regionalny';

  @override
  String get transitModeHighSpeedTrain => 'Pociąg dużych prędkości';

  @override
  String get transitModeLongDistanceTrain => 'Pociąg dalekobieżny';

  @override
  String get transitModeNightTrain => 'Pociąg nocny';

  @override
  String get transitModeSuburbanTrain => 'Pociąg podmiejski';

  @override
  String get transitModeFerry => 'Prom';

  @override
  String get transitModeCableCar => 'Kolej linowa';

  @override
  String get transitModeAerialLift => 'Wyciąg krzesełkowy';

  @override
  String get transitModeFunicular => 'Kolejka linowa';

  @override
  String get transitModeMonorail => 'Kolej jednoszynowa';

  @override
  String get pedestrianFoot => 'Pieszo';

  @override
  String get pedestrianWheelchair => 'Wózek inwalidzki';

  @override
  String get pedestrianBlind => 'Niewidomy';

  @override
  String get bicycleRoad => 'Szosowy';

  @override
  String get bicycleHybrid => 'Hybrydowy';

  @override
  String get bicycleCross => 'Przełajowy';

  @override
  String get bicycleMountain => 'Górski';

  @override
  String get weekdayMon => 'Pon';

  @override
  String get weekdayTue => 'Wt';

  @override
  String get weekdayWed => 'Śr';

  @override
  String get weekdayThu => 'Czw';

  @override
  String get weekdayFri => 'Pt';

  @override
  String get weekdaySat => 'Sob';

  @override
  String get weekdaySun => 'Ndz';

  @override
  String get hoursClosed => 'Zamknięte';

  @override
  String get hours24 => '24 godziny';

  @override
  String get free => 'Bezpłatnie';

  @override
  String get paymentCash => 'Gotówka';

  @override
  String get paymentCoins => 'Monety';

  @override
  String get paymentBanknotes => 'Banknoty';

  @override
  String get paymentCheque => 'Czek';

  @override
  String get paymentContactless => 'Zbliżeniowo';

  @override
  String get paymentQrCode => 'Kod QR';

  @override
  String get paymentMembershipCard => 'Karta członkowska';

  @override
  String get paymentElectronicPurse => 'Portfel elektroniczny';

  @override
  String get paymentStoredValueCard => 'Karta przedpłacona';

  @override
  String get paymentFuelCards => 'Karty paliwowe';

  @override
  String get voiceSearch => 'Wyszukiwanie głosowe';

  @override
  String get assistantListening => 'Słucham…';

  @override
  String get assistantThinking => 'Myślę…';

  @override
  String get assistantSpeaking => 'Mówię…';

  @override
  String assistantRunningTool(String name) {
    return 'Uruchamiam $name…';
  }

  @override
  String get assistantTypeHint => 'Wpisz polecenie';

  @override
  String get assistantSend => 'Wyślij';

  @override
  String get assistantError => 'Asystent jest niedostępny';

  @override
  String get assistantProviderMissing =>
      'Dodaj dostawcę wnioskowania w Ustawieniach, aby korzystać z asystenta głosowego.';

  @override
  String get assistantOpenSettings => 'Otwórz ustawienia';

  @override
  String get assistantMicStart => 'Mów';

  @override
  String get assistantMicStop => 'Zatrzymaj słuchanie';

  @override
  String get assistantVoiceUnavailable =>
      'Wprowadzanie głosowe jest tu niedostępne — wpisz tekst.';

  @override
  String get assistantSetUpVoice => 'Skonfiguruj głos';

  @override
  String get settingsAiVoiceModel => 'Model głosowy';

  @override
  String get speechModelTitle => 'Model głosowy offline';

  @override
  String get speechModelIntro =>
      'Mowa jest rozpoznawana na tym urządzeniu, więc nic, co powiesz, nie opuszcza telefonu. Do dostawcy wnioskowania trafia tylko tekst.';

  @override
  String get speechModelNotInstalled => 'Nie zainstalowano';

  @override
  String get speechModelInstalled => 'Zainstalowano';

  @override
  String get speechModelCredit => 'Fluid Speech Mini od FluidVoice · CC BY 4.0';

  @override
  String get speechKindRuntime => 'Silnik mowy';

  @override
  String get speechKindMicrophone => 'Dostęp do mikrofonu';

  @override
  String get speechKindStorage => 'Miejsce na dysku';

  @override
  String get speechKindNetwork => 'Źródło pobierania';

  @override
  String get speechKindModel => 'Plik modelu';

  @override
  String get speechStatePass => 'Gotowe';

  @override
  String get speechStateWarn => 'Niedostępne';

  @override
  String get speechStateFail => 'Brak';

  @override
  String get speechStateUnknown => 'Nieznane';

  @override
  String get speechMicrophoneDenied => 'Nie przyznano';

  @override
  String speechStorageFree(String size) {
    return '$size wolne';
  }

  @override
  String speechStorageNeeded(String size) {
    return 'wymagane $size';
  }

  @override
  String get speechRuntimeMissingNote =>
      'Ta kompilacja nie ma jeszcze silnika mowy na urządzeniu, więc wprowadzanie głosowe nie działa. Model możesz mimo to pobrać, aby był gotowy.';

  @override
  String get speechDownload => 'Pobierz model';

  @override
  String get speechResume => 'Wznów pobieranie';

  @override
  String get speechCancel => 'Anuluj pobieranie';

  @override
  String get speechRemove => 'Usuń model';

  @override
  String get speechDownloading => 'Pobieranie…';

  @override
  String speechProgress(String received, String total) {
    return '$received z $total';
  }

  @override
  String get settingsAiSection => 'Asystent AI';

  @override
  String get settingsAiProvider => 'Dostawca wnioskowania';

  @override
  String get settingsAiProviderNotConfigured => 'Nie skonfigurowano';

  @override
  String settingsAiProviderSummary(String model, String host) {
    return '$model · $host';
  }

  @override
  String get settingsAiVoiceSearch => 'Wyszukiwanie głosowe';

  @override
  String get settingsAiVoiceSearchSubtitle =>
      'Dotknij mikrofonu na pasku wyszukiwania i mów: asystent może wyszukiwać i sterować mapą za Ciebie.';

  @override
  String get settingsAiProviderIntro =>
      'Połącz asystenta z dowolnym punktem końcowym czatu zgodnym z OpenAI. Podaj adres bazowy, identyfikator modelu i, jeśli trzeba, klucz API.';

  @override
  String get settingsAiBaseUrl => 'Adres bazowy';

  @override
  String get settingsAiBaseUrlHint => 'https://api.example.com/v1';

  @override
  String get settingsAiModel => 'Model';

  @override
  String get settingsAiModelHint => 'gpt-4o-mini';

  @override
  String get settingsAiApiKey => 'Klucz API';

  @override
  String get settingsAiApiKeyHint => 'Opcjonalny';

  @override
  String get settingsAiSystemPrompt => 'Prompt systemowy';

  @override
  String get settingsAiSystemPromptHint =>
      'Opcjonalne instrukcje dla asystenta';

  @override
  String get settingsAiSaved => 'Zapisano dostawcę wnioskowania';
}
