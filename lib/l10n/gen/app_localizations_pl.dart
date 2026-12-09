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
}
