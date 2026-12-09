// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Maps';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageSystemSubtitle =>
      'Uses your device language when it is supported';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'German';

  @override
  String get languagePolish => 'Polish';

  @override
  String get onboardingWelcome => 'Welcome to Camelus Maps';

  @override
  String get onboardingTagline =>
      'A private, open map for exploring the places around you.';

  @override
  String get onboardingAccept => 'Accept & continue';

  @override
  String get onboardingLocationTitle => 'Turn on location';

  @override
  String get onboardingLocationBody =>
      'See your area on the map, search for places and get turn-by-turn directions.';

  @override
  String get onboardingLocationPrivacy => 'Your location stays on your device.';

  @override
  String get onboardingAllowLocation => 'Allow location & continue';

  @override
  String get onboardingNotNow => 'Not now';

  @override
  String get onboardingLegalPrefix => 'By continuing, you accept our ';

  @override
  String get onboardingLegalAnd => ' and ';

  @override
  String get legalTerms => 'Terms of Service';

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String get searchHere => 'Search here';

  @override
  String get voiceSearchComingSoon => 'Voice search (coming soon)';

  @override
  String get you => 'You';

  @override
  String get layers => 'Layers';

  @override
  String get compassNorthUpFollowing =>
      'North up — tap to follow the direction you face';

  @override
  String get compassDirectionUp => 'Direction up — tap to keep north up';

  @override
  String get compassResetBearing => 'Reset bearing';

  @override
  String get locationUnavailableLastKnown =>
      'Location unavailable — showing your last known location';

  @override
  String get followingLocation => 'Following your location';

  @override
  String get showMyLocation => 'Show my location';

  @override
  String get chooseCategories => 'Choose categories';

  @override
  String get mapType => 'Map type';

  @override
  String get mapStyleDefault => 'Default';

  @override
  String get mapStyleSatellite => 'Satellite';

  @override
  String get mapStyleTerrain => 'Terrain';

  @override
  String get traffic => 'Traffic';

  @override
  String get trafficSubtitle => 'Realtime conditions overlay';

  @override
  String get trafficOverlay => 'Traffic overlay';

  @override
  String get searchThisArea => 'Search this area';

  @override
  String get nearby => 'Nearby';

  @override
  String get close => 'Close';

  @override
  String get couldNotLoadPlaces => 'Could not load places';

  @override
  String noPlacesFoundWithin(String limit) {
    return 'No places found within $limit';
  }

  @override
  String tapToSearchNearbyHint(int pinned, int max) {
    return 'Tap to search nearby · long press to pin to the top ($pinned/$max)';
  }

  @override
  String pinLimitReached(int max) {
    return 'You can pin up to $max categories';
  }

  @override
  String categoryPinned(String category) {
    return '$category pinned';
  }

  @override
  String categoryUnpinned(String category) {
    return '$category unpinned';
  }

  @override
  String get setHome => 'Set home';

  @override
  String get setWork => 'Set work';

  @override
  String get back => 'Back';

  @override
  String get searchUnavailable => 'Search is unavailable right now.';

  @override
  String get noResults => 'No results';

  @override
  String get showOnMap => 'Show on map';

  @override
  String get noRecentSearches => 'No recent searches yet';

  @override
  String get savedHome => 'Home';

  @override
  String get savedWork => 'Work';

  @override
  String get add => 'Add';

  @override
  String removeNamed(String name) {
    return 'Remove $name';
  }

  @override
  String get recent => 'Recent';

  @override
  String get clearRecents => 'Clear recents';

  @override
  String get search => 'Search';

  @override
  String get directions => 'Directions';

  @override
  String get more => 'More';

  @override
  String get removeFromRecent => 'Remove from recent';

  @override
  String get retry => 'Retry';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabContribute => 'Contribute';

  @override
  String get friends => 'Friends';

  @override
  String get recentTrips => 'Recent trips';

  @override
  String get savedPlacesTitle => 'Saved';

  @override
  String get savedPlaces => 'Saved places';

  @override
  String get loadingSavedPlaces => 'Loading saved places…';

  @override
  String get couldNotLoadSavedPlaces => 'Could not load saved places';

  @override
  String get noSavedPlaces => 'No saved places yet';

  @override
  String get contributionsUnavailable => 'Contributions are not available yet';

  @override
  String get contributionsSubtitle => 'Place suggestions and edits come later';

  @override
  String get mapSurfacePlaceholder => 'Map surface (Mapbox lands in M2)';

  @override
  String get offlineMessage =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get unsupportedCategoryProvider =>
      'This search provider can\'t browse that category. Pick another provider in Settings.';

  @override
  String friendReviewPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get friendReviewLabel => 'Friend\'s review';

  @override
  String get friendReviewsLabel => 'Friend\'s reviews';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get share => 'Share';

  @override
  String get writeReview => 'Write a review';

  @override
  String get freeOfCharge => 'Free of charge';

  @override
  String priceTooltip(String short, String value) {
    return '$short · about $value per person';
  }

  @override
  String get call => 'Call';

  @override
  String get website => 'Website';

  @override
  String get tabDepartures => 'Departures';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabReviews => 'Reviews';

  @override
  String get tabPhotos => 'Photos';

  @override
  String get copyAddress => 'Copy address';

  @override
  String get wheelchairAccessible => 'Wheelchair accessible';

  @override
  String get notWheelchairAccessible => 'Not wheelchair accessible';

  @override
  String get noMoreDetails => 'No more details yet';

  @override
  String get removed => 'Removed';

  @override
  String get addressCopied => 'Address copied';

  @override
  String get noDialler => 'No dialler available';

  @override
  String get noEmailApp => 'No e-mail app available';

  @override
  String get noBrowser => 'No browser available';

  @override
  String get shareTextCopied => 'Share text copied';

  @override
  String get takeawayAvailable => 'Takeaway available';

  @override
  String get takeawayOnly => 'Takeaway only';

  @override
  String get noTakeaway => 'No takeaway';

  @override
  String takeawayNamed(String value) {
    return 'Takeaway: $value';
  }

  @override
  String pickTargetHint(String target) {
    return 'Long-press the map to set the $target.';
  }

  @override
  String get modeCycle => 'Cycle';

  @override
  String get modeTransit => 'Transit';

  @override
  String get modeWalk => 'Walk';

  @override
  String get modeDrive => 'Drive';

  @override
  String get start => 'Start';

  @override
  String get simulateGuidance => 'Simulate guidance';

  @override
  String get couldNotFindRoute => 'Could not find a route';

  @override
  String arrivesAt(String time) {
    return 'Arrives $time';
  }

  @override
  String routeNumbered(int number, String duration) {
    return 'Route $number · $duration';
  }

  @override
  String get endpointStart => 'start';

  @override
  String get endpointDestination => 'destination';

  @override
  String get endpointStop => 'stop';

  @override
  String get endpointNewStop => 'new stop';

  @override
  String get chooseStart => 'Choose a start';

  @override
  String get chooseDestination => 'Choose a destination';

  @override
  String get addStop => 'Add a stop';

  @override
  String get changeStop => 'Change stop';

  @override
  String get yourLocation => 'Your location';

  @override
  String get chooseOnMap => 'Choose on map';

  @override
  String get longPressMap => 'Long-press the map';

  @override
  String get clear => 'Clear';

  @override
  String get exitDirections => 'Exit directions';

  @override
  String get routeOptions => 'Route options';

  @override
  String get swapStartDestination => 'Swap start and destination';

  @override
  String get clearRoute => 'Clear route';

  @override
  String get removeStop => 'Remove stop';

  @override
  String get done => 'Done';

  @override
  String get exit => 'Exit';

  @override
  String get tripComplete => 'Trip complete';

  @override
  String get locationUnavailable => 'Location unavailable';

  @override
  String get routeOverview => 'Route overview';

  @override
  String get recenter => 'Re-center';

  @override
  String get searchAlongRoute => 'Search along route';

  @override
  String get showTrafficOnMap => 'Show traffic on map';

  @override
  String get showSatelliteMap => 'Show satellite map';

  @override
  String get youHaveArrived => 'You have arrived';

  @override
  String get rerouting => 'Rerouting…';

  @override
  String get arrived => 'Arrived';

  @override
  String walkTo(String destination) {
    return 'Walk to $destination';
  }

  @override
  String get yourDestination => 'your destination';

  @override
  String getOffAt(String stop) {
    return 'Get off at $stop';
  }

  @override
  String rideTo(String stop) {
    return 'Ride to $stop';
  }

  @override
  String boardLineTo(String line, String headsign) {
    return 'Board $line to $headsign';
  }

  @override
  String get statDistance => 'Distance';

  @override
  String get statSpeed => 'Speed';

  @override
  String get statToEnd => 'To end';

  @override
  String get statAverageSpeed => 'Average speed';

  @override
  String get statElapsed => 'Elapsed';

  @override
  String get statTimeLeft => 'Time left';

  @override
  String get statArrives => 'Arrives';

  @override
  String get statTotalDistance => 'Total distance';

  @override
  String get statTotal => 'Total';

  @override
  String transitToGo(String value, String unit) {
    return 'Public transport • $value $unit to go';
  }

  @override
  String atDestination(String destination) {
    return 'at $destination';
  }

  @override
  String get destination => 'Destination';

  @override
  String get settings => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsNotSignedIn => 'Not signed in';

  @override
  String get settingsSignInSubtitle => 'Sign in to share your live location';

  @override
  String get settingsSignedIn => 'Signed in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signedOut => 'Signed out';

  @override
  String get settingsDistanceUnits => 'Distance units';

  @override
  String get unitMetric => 'Metric';

  @override
  String get unitImperial => 'Imperial';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsSearchProvider => 'Search provider';

  @override
  String get settingsMapboxSubtitle => 'Mapbox Geocoding and Search Box';

  @override
  String get settingsMapboxNoToken =>
      'Needs an access token — OpenStreetMap is used instead';

  @override
  String get settingsOsmSubtitle =>
      'Photon search and Overpass places (no account)';

  @override
  String get settingsCamelusSubtitle =>
      'Photon, Overpass, Valhalla and transit via camelus.app';

  @override
  String get settingsCamelusNoKey =>
      'Needs an API key — OpenStreetMap is used instead';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get off => 'Off';

  @override
  String get settingsPushStatus => 'Push status';

  @override
  String get settingsPushNoBackend =>
      'No push backend configured in this build';

  @override
  String get settingsPushNotSupported => 'Not supported on this platform';

  @override
  String get settingsPushRegisteredFirebase => 'Registered over Firebase';

  @override
  String get settingsPushPermissionDenied =>
      'Notifications are not allowed in system settings';

  @override
  String get settingsPushWaitingServer =>
      'Registered, waiting for the server (Firebase)';

  @override
  String get settingsPushNotRegistered => 'Not registered yet';

  @override
  String get settingsTripsToKeep => 'Trips to keep';

  @override
  String get settingsTripsKeepSubtitle =>
      'The oldest recorded trips are deleted automatically';

  @override
  String get settingsTripsRecordingOff =>
      'Recording is off — new trips are not saved';

  @override
  String get settingsDeveloper => 'Developer';

  @override
  String get settingsShowOsmTags => 'Show all OpenStreetMap tags';

  @override
  String get settingsShowOsmTagsSubtitle =>
      'List every raw OSM tag on the place details sheet';

  @override
  String get settingsAppUpdate => 'App update';

  @override
  String settingsVersionCode(int code) {
    return 'Version code $code';
  }

  @override
  String settingsVersionName(String version, int code) {
    return '$version ($code)';
  }

  @override
  String get settingsInstallingUpdate => 'Installing the update…';

  @override
  String get settingsInstallLatest => 'Install the latest version now.';

  @override
  String settingsChangesMore(String first, int count) {
    return '$first  (+$count more)';
  }

  @override
  String settingsUpdateAvailable(String version) {
    return 'Update available — $version';
  }

  @override
  String get settingsUpdate => 'Update';

  @override
  String get settingsUpdateCheckFailed => 'Could not check for updates';

  @override
  String get settingsTryAgain => 'Try again later.';

  @override
  String get settingsCheckingUpdates => 'Checking for updates…';

  @override
  String get settingsUpToDate => 'You are up to date';

  @override
  String get settingsCheckUpdates => 'Check for updates';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsClearRecentSearches => 'Clear recent searches';

  @override
  String get settingsRecentCleared => 'Recent searches cleared';

  @override
  String get settingsAbout => 'About OpenMaps';

  @override
  String get settingsOffline => 'Offline';

  @override
  String get settingsOfflineSubtitle =>
      'Searches and directions need a connection';

  @override
  String get settingsLegal => 'Legal';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutMapData =>
      'Map data © Mapbox and OpenStreetMap contributors (ODbL). Search by Mapbox or OpenStreetMap (Photon + Overpass). Routing by Valhalla and public transport by Transitous (transitous.org/sources) or the Camelus map services.';

  @override
  String get aboutCamelus =>
      'Camelus Maps, open map data with social features, built for exploring.';

  @override
  String get unknown => 'Unknown';

  @override
  String get installedVersion => 'Installed version';

  @override
  String get addStopMenu => 'Add stop';

  @override
  String get openNow => 'Open now';

  @override
  String get closingSoon => 'Closing soon';

  @override
  String get openingSoon => 'Opening soon';

  @override
  String get closedNow => 'Closed now';

  @override
  String closesAt(String time) {
    return 'Closes $time';
  }

  @override
  String opensAt(String time) {
    return 'Opens $time';
  }

  @override
  String get hoursNotListed => 'Hours not listed';
}
