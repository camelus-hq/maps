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
  String get onboardingAlphaTitle => 'Welcome to the alpha';

  @override
  String get onboardingAlphaBody =>
      'Camelus Maps is early alpha software: expect rough edges and the occasional bug. If something goes wrong, tap the red alpha banner in the top-right corner to report it.';

  @override
  String get onboardingAlphaRegionsTitle => 'Currently available in';

  @override
  String get onboardingAlphaBannerHint => 'tap to send feedback';

  @override
  String get regionGermany => 'Germany';

  @override
  String get regionPoland => 'Poland';

  @override
  String get regionAustria => 'Austria';

  @override
  String get onboardingContinue => 'Got it';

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
  String get toward => 'Toward';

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
  String get settingsControlServer => 'Control server (MCP)';

  @override
  String get settingsControlServerSubtitle =>
      'Let agents and tools drive the app over your network';

  @override
  String get settingsControlServerConnect => 'Connection details';

  @override
  String get settingsControlServerConnectSubtitle =>
      'Address, token and how to connect';

  @override
  String get settingsControlServerHelpTitle => 'Control server';

  @override
  String settingsControlServerHelpIntro(int port, int mcpPort) {
    return 'When on, the app serves two things on ports $port and $mcpPort: a JSON-lines control channel (used by the bridge) and an MCP-over-HTTP endpoint. A release build is reachable on your local network; a development build only on this device via ADB.';
  }

  @override
  String get settingsControlServerHelpWarning =>
      'Anyone who can reach these ports can drive the whole app and read its data. Only enable it on a trusted network, and turn it off when you are done.';

  @override
  String get settingsControlServerHelpDeviceAddress => 'Device address';

  @override
  String get settingsControlServerHelpNoNetwork => 'Not connected to a network';

  @override
  String get settingsControlServerHelpMcpEndpoint => 'MCP endpoint';

  @override
  String get settingsControlServerHelpControlPort => 'Control port';

  @override
  String get settingsControlServerHelpToken => 'Token';

  @override
  String get settingsControlServerHelpTokenDev =>
      'Not required in development builds';

  @override
  String get settingsControlServerHelpMcpClient =>
      'Add to your MCP client (HTTP)';

  @override
  String get settingsControlServerHelpBridge =>
      'Or run the bridge over the network';

  @override
  String get settingsControlServerHelpAdb =>
      'Development build (ADB port forward)';

  @override
  String get settingsControlServerCopy => 'Copy';

  @override
  String get settingsControlServerCopied => 'Copied to clipboard';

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

  @override
  String get addFriendTitle => 'Add friend';

  @override
  String get addFriendTabMyCode => 'My code';

  @override
  String get addFriendTabScan => 'Scan';

  @override
  String get addFriendSignInTitle => 'Sign in to show your code';

  @override
  String get addFriendSignInBody =>
      'Your friends add you by scanning your Nostr public key.';

  @override
  String get signInWithNostr => 'Sign in with Nostr';

  @override
  String get addFriendScanHint => 'Let a friend scan this to add you';

  @override
  String get addFriendPublicKeyLabel => 'YOUR PUBLIC KEY';

  @override
  String get addFriendCopyKey => 'Copy my public key';

  @override
  String get addFriendPublicKeyNotice =>
      'This is your public key — it is safe to share. Your private key never leaves this device.';

  @override
  String get addFriendPublicKeyCopied => 'Public key copied';

  @override
  String get addFriendCameraHint =>
      'Point the camera at your friend\'s Nostr public key (npub) QR code, or paste the key below.';

  @override
  String get addFriendKeyHint => 'npub or hex public key';

  @override
  String get addFriendAddThis => 'Add this friend';

  @override
  String get addFriendErrorEmpty => 'Scan or paste a Nostr public key.';

  @override
  String get addFriendErrorInvalid =>
      'That is not a Nostr public key (npub… or 64 hex characters).';

  @override
  String get addFriendAdded => 'Friend added';

  @override
  String get addFriendCameraUnavailable => 'Camera unavailable';

  @override
  String get addFriendCameraUnavailableBody =>
      'This device has no usable camera. Paste the npub below instead.';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get saveProfile => 'Save profile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get couldNotLoadYourProfile => 'Could not load your profile';

  @override
  String get relaysTitle => 'Relays';

  @override
  String get relaysIntro =>
      'Relays are the servers that carry your Nostr activity. NIP-65 relays can be used for your inbox (reading), your outbox (publishing) or both; DM relays receive your encrypted messages.';

  @override
  String get saveRelays => 'Save relays';

  @override
  String get relaysSaved => 'Relays saved';

  @override
  String get couldNotLoadYourRelays => 'Could not load your relays';

  @override
  String get friendUpdatedJustNow => 'Updated just now';

  @override
  String get friendNotSharing => 'Not sharing right now';

  @override
  String friendDistanceAway(String distance) {
    return '$distance away';
  }

  @override
  String friendAboutMinWalk(int minutes) {
    return ' · About $minutes min walk';
  }

  @override
  String friendSharingUntil(String time) {
    return 'Sharing until $time';
  }

  @override
  String friendMinLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min left',
      one: '1 min left',
    );
    return '$_temp0';
  }

  @override
  String friendMessageName(String name) {
    return 'Message $name';
  }

  @override
  String get friendMessageHint =>
      'Messages are sent as private (end-to-end) Nostr direct messages.';

  @override
  String get friendStoppedSharingTitle => 'This friend has stopped sharing';

  @override
  String get friendStoppedSharingBody => 'Their location is no longer visible.';

  @override
  String get friendLiveLocationCategory => 'Live location';

  @override
  String friendMessageSent(String name) {
    return 'Message sent to $name';
  }

  @override
  String get live => 'Live';

  @override
  String get friendMessageFieldHint => 'Write a message';

  @override
  String get cancel => 'Cancel';

  @override
  String get send => 'Send';

  @override
  String get manageFriendsTitle => 'Manage friends';

  @override
  String get shareLiveLocation => 'Share live location';

  @override
  String get friendsSignedOutTitle => 'See where your friends are';

  @override
  String get friendsSignedOutBody =>
      'Sign in with Nostr to follow your friends and share your live location with them.';

  @override
  String get couldNotLoadYourFriends => 'Could not load your friends';

  @override
  String get friendsSectionLiveNow => 'LIVE NOW';

  @override
  String get friendsSectionAll => 'ALL FRIENDS';

  @override
  String get noFriendsYet => 'No friends yet';

  @override
  String get friendsEmptyBody =>
      'Add people to your \"friends\" list to share your live location with them.';

  @override
  String get addFriends => 'Add friends';

  @override
  String get friendLabel => 'Friend';

  @override
  String friendsLiveDistance(String distance) {
    return 'Live · $distance away';
  }

  @override
  String friendsNotSharingName(String name) {
    return '$name is not sharing right now';
  }

  @override
  String get following => 'Following';

  @override
  String get manageFriendsSignIn =>
      'Sign in with Nostr to manage your friends.';

  @override
  String get manageFriendsEmptyBody =>
      'Add people from the people you follow, or scan their npub QR code. Only these people can see your live location.';

  @override
  String get remove => 'Remove';

  @override
  String manageFriendsRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String manageFriendsRemoveConfirm(String name) {
    return 'Remove $name?';
  }

  @override
  String get manageFriendsRemoveBody =>
      'They will no longer be able to see your live location.';

  @override
  String get couldNotLoadFollowing => 'Could not load who you follow';

  @override
  String get followingFilterHint => 'Filter people you follow';

  @override
  String get followingEmptyTitle => 'You do not follow anyone yet';

  @override
  String get followingNoMatches => 'No matches';

  @override
  String get followingEmptyBody =>
      'Follow people on Nostr first, then add them here.';

  @override
  String get followingNoMatchesBody => 'Try a different name or key.';

  @override
  String get followingAdded => 'Added';

  @override
  String followingAddedName(String name) {
    return 'Added $name';
  }

  @override
  String get manageFriendsPrivacyNote =>
      'Only you can see this list. It is stored encrypted in your own Nostr set, so relays never learn who your friends are.';

  @override
  String get profileRowSubtitle => 'Name, bio and picture';

  @override
  String get profileRelaysSubtitle =>
      'Where your notes and messages are carried';

  @override
  String get profileFriendsSubtitle =>
      'See who is sharing and share your location';

  @override
  String get profilePublicNotice =>
      'Your profile and relay lists are public. Your live location is end-to-end encrypted to the friends you pick — relays never see your coordinates, your name or who you are.';

  @override
  String get shareLiveTitle => 'Let friends find you';

  @override
  String get shareLiveSubtitle => 'You choose who sees it and for how long.';

  @override
  String get shareLiveWithLabel => 'SHARE WITH';

  @override
  String get shareLiveDurationLabel => 'FOR HOW LONG?';

  @override
  String shareLiveStopAt(String time) {
    return 'Sharing will stop automatically at $time.';
  }

  @override
  String get shareLiveStop => 'Stop sharing';

  @override
  String get shareLiveNoneSelected => 'None selected';

  @override
  String shareLiveSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get shareLiveSelectFriends => 'Select friends to share with';

  @override
  String shareLiveWithFriends(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share live with $count friends',
      one: 'Share live with 1 friend',
    );
    return '$_temp0';
  }

  @override
  String get checkConnection => 'Check your connection and try again.';

  @override
  String get shareLiveNoFriendsBody =>
      'Add people to your friends list to share your location with them.';

  @override
  String get shareLiveSharingWithYou => 'Sharing live with you';

  @override
  String get shareLiveNobodyYet => 'Nobody yet';

  @override
  String shareLiveOnlyName(String name) {
    return 'Only $name';
  }

  @override
  String shareLiveNameAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String shareLiveOnlyMore(String names, int count) {
    return 'Only $names and $count more';
  }

  @override
  String shareLiveWhoCanSee(String who) {
    return '$who can see your location';
  }

  @override
  String get shareLivePrivacyNote =>
      'The share is end-to-end encrypted to each friend, and your friends list is private. Anyone you do not select cannot see it.';

  @override
  String get shareLiveSignInTitle => 'Sign in to share your location';

  @override
  String get shareLiveSignInBody =>
      'Live location is shared with friends over Nostr, encrypted to each of them.';

  @override
  String get shareLiveStarted => 'You are sharing your live location';

  @override
  String get pushLiveShareSharing => 'is sharing their location with you';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInFailedDefault => 'Could not sign in. Try again.';

  @override
  String get signInTitle => 'Sign in to Nostr';

  @override
  String get signInBody =>
      'A Nostr identity lets you share your live location with friends, encrypted to each of them.';

  @override
  String get signInSignerAppLabel => 'SIGNER APP';

  @override
  String get signInWithSignerApp => 'Sign in with a signer app';

  @override
  String get signInSignerAppHint =>
      'Approves a sign-in request in an installed Nostr signer app (for example Amber) — your key never enters Maps.';

  @override
  String get signInBunkerLabel => 'BUNKER';

  @override
  String get signInWithBunker => 'Connect with a bunker';

  @override
  String get signInPrivateKeyLabel => 'PRIVATE KEY';

  @override
  String get signInPrivateKeyHint => 'nsec… or 64-character hex key';

  @override
  String get signInWithPrivateKey => 'Sign in with a private key';

  @override
  String get signInPrivateKeyNotice =>
      'Your private key never leaves this device. Only paste it into apps you trust.';

  @override
  String get signInNewTitle => 'New to Nostr?';

  @override
  String get signInNewBody =>
      'Create a new identity — we generate the keys and walk you through your profile and relays.';

  @override
  String get signInCreateIdentity => 'Create a new identity';

  @override
  String get signInApproveTitle => 'Approve the connection';

  @override
  String get signInOpenLink => 'Open link';

  @override
  String get signUpTitle => 'Create your identity';

  @override
  String signUpStep(int step) {
    return 'Step $step of 3';
  }

  @override
  String get signUpCreateFailed => 'Could not create an identity. Try again.';

  @override
  String get signUpIdentityTitle => 'Create a new Nostr identity';

  @override
  String get signUpIdentityBody =>
      'We generate a key pair on this device. Your public key lets people find you; your private key (nsec) is how you sign in — nobody else should ever see it.';

  @override
  String get signUpCreateMyIdentity => 'Create my identity';

  @override
  String get signUpSaveKeyTitle => 'Save your private key';

  @override
  String get signUpSaveKeyBody =>
      'This is the only time we show it. Store it somewhere safe — with it anyone can control your identity, and without it you cannot sign back in.';

  @override
  String get signUpSavedKeyContinue => 'I saved my key — continue';

  @override
  String get signUpProfileTitle => 'Your profile';

  @override
  String get signUpProfileBody =>
      'Add a name, a short bio and a picture so friends recognise you. You can change all of this later.';

  @override
  String get signUpSaveAndContinue => 'Save and continue';

  @override
  String get signUpSkip => 'Skip for now';

  @override
  String get signUpRelaysTitle => 'Your relays';

  @override
  String get signUpRelaysBody =>
      'Relays are the servers that carry your notes and messages. We have filled in a good default for both lists; change them any time.';

  @override
  String get signUpFinish => 'Finish';

  @override
  String get signUpSetUpLater => 'Set up later';

  @override
  String get signUpDoneTitle => 'You are all set';

  @override
  String get signUpDoneBody =>
      'Your identity is ready. Find friends, share your live location and explore the map.';

  @override
  String get signUpGoToProfile => 'Go to my profile';

  @override
  String get signUpPrivateKeyTitle => 'Private key (nsec)';

  @override
  String get signUpHidePrivateKey => 'Hide private key';

  @override
  String get signUpShowPrivateKey => 'Show private key';

  @override
  String get signUpCopyKey => 'Copy key';

  @override
  String get signUpPrivateKeyCopied => 'Private key copied';

  @override
  String friendsLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends live',
      one: '1 friend live',
    );
    return '$_temp0';
  }

  @override
  String get friendsNoOneSharing => 'No friend is sharing right now';

  @override
  String liveShareFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String liveShareVisibleTo(String friends, String time, String left) {
    return 'Visible to $friends until $time ($left left)';
  }

  @override
  String get liveShareChooseSubtitle => 'Choose who sees it and for how long.';

  @override
  String get liveShareActiveTitle => 'Sharing your live location';

  @override
  String get liveShareOffTitle => 'Your live location is off';

  @override
  String get liveShareStop => 'Stop';

  @override
  String get liveShareShareLive => 'Share live';

  @override
  String get couldNotReadImage => 'Could not read that image';

  @override
  String get imageFormatNotSupported => 'That image format is not supported';

  @override
  String get couldNotOpenPhotoPicker => 'Could not open the photo picker';

  @override
  String get avatarDragToMove => 'Drag to move, slide to zoom';

  @override
  String get avatarTapToChange => 'Tap a picture to change it';

  @override
  String get avatarAddPicture => 'Add a profile picture';

  @override
  String get avatarOpening => 'Opening…';

  @override
  String get avatarChangePhoto => 'Change photo';

  @override
  String get avatarChoosePhoto => 'Choose photo';

  @override
  String get couldNotReadImageRetry =>
      'Could not read that image. Try another one.';

  @override
  String get couldNotSaveProfile => 'Could not save your profile. Try again.';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNameHint => 'Your name';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioHint => 'A few words about you';

  @override
  String get profileFormPublicNotice =>
      'Your name, bio and picture are public. Anyone can see them, and other apps may copy them — so do not put anything private here.';

  @override
  String get qrNoCode => 'No code to show yet';

  @override
  String get relaysKeepOne => 'Keep at least one relay.';

  @override
  String get couldNotSaveRelays => 'Could not save your relays. Try again.';

  @override
  String get relaysNip65Title => 'NIP-65 relays';

  @override
  String get relaysNip65Body =>
      'Where you publish and read notes. Mark each one as your inbox (reading), your outbox (publishing) or both.';

  @override
  String get relayMarkerBoth => 'Both';

  @override
  String get relayMarkerInbox => 'Inbox';

  @override
  String get relayMarkerOutbox => 'Outbox';

  @override
  String get relaysDmTitle => 'Direct message relays';

  @override
  String get relaysDmBody =>
      'Where friends send you encrypted (NIP-17) messages and live locations.';

  @override
  String get relaysPublicNotice =>
      'Your relay lists are public. Anyone can see which relays you use — that is normal and how the network finds you.';

  @override
  String get relayErrorEnter => 'Enter a relay URL.';

  @override
  String get relayErrorScheme => 'A relay URL starts with wss:// or ws://';

  @override
  String get relayErrorInvalid => 'That does not look like a valid relay URL.';

  @override
  String get removeRelay => 'Remove relay';

  @override
  String get couldNotLoadReviews => 'Could not load reviews';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get beFirstToReview => 'Be the first to review';

  @override
  String get noFriendReviewsYet => 'No reviews from friends yet';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String reviewAverageLabel(String stars, String count) {
    return 'Review average $stars · $count';
  }

  @override
  String get friendReviewsShowing => 'Showing your friends’ reviews';

  @override
  String get friendReviewsRecommended => 'Recommended by your friends';

  @override
  String friendsReviewedPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends have reviewed this place',
      one: '1 friend has reviewed this place',
    );
    return '$_temp0';
  }

  @override
  String get helpful => 'Helpful';

  @override
  String get shareReview => 'Share review';

  @override
  String get reviewOptions => 'Review options';

  @override
  String get reviewReported => 'Thanks — this review was reported';

  @override
  String get editReview => 'Edit review';

  @override
  String get report => 'Report';

  @override
  String reviewedByShort(String name) {
    return '$name reviewed this place';
  }

  @override
  String get reviewCopied => 'Review copied';

  @override
  String get reviewPublished => 'Review published';

  @override
  String get reviewEditAnytime => 'You can edit your review anytime.';

  @override
  String get reviewHowWasVisit => 'How was your visit?';

  @override
  String reviewOutOfFive(int stars) {
    return '$stars out of 5';
  }

  @override
  String get reviewPricePerPerson => 'Price per person';

  @override
  String get reviewYourReview => 'Your review';

  @override
  String get reviewPlaceholder =>
      'Share details of your own experience at this place';

  @override
  String get reviewAddPhotos => 'Add photos';

  @override
  String get reviewRemovePhoto => 'Remove photo';

  @override
  String get reviewVisibilityFriends => 'Share with friends';

  @override
  String get reviewVisibilityPublic => 'Public review';

  @override
  String get reviewVisibilityFriendsBody =>
      'Only your friends can see this review.';

  @override
  String get reviewVisibilityPublicBody => 'Anyone can see this review.';

  @override
  String get reviewChoosePrice => 'Choose a price range to publish.';

  @override
  String get reviewFriendsUnavailable =>
      'Friends-only reviews are not available yet.';

  @override
  String get reviewPublish => 'Publish review';

  @override
  String get couldNotReadPhoto => 'Could not read that photo';

  @override
  String get reviewRatingPoor => 'Poor';

  @override
  String get reviewRatingFair => 'Fair';

  @override
  String get reviewRatingGood => 'Good';

  @override
  String get reviewRatingGreat => 'Great';

  @override
  String get reviewRatingExcellent => 'Excellent';

  @override
  String get feedbackThanks => 'Thanks! Your feedback was sent.';

  @override
  String get feedbackSend => 'Send feedback';

  @override
  String get feedbackIntro =>
      'Your report goes straight to the OpenMaps team end-to-end encrypted. Please describe your issue and add a user story.\n\n';

  @override
  String get feedbackExamplePrefix => 'Example user story: ';

  @override
  String get feedbackExampleAsA => '“As a ';

  @override
  String get feedbackExampleUser => 'user';

  @override
  String get feedbackExampleWant => ', I want to be able to ';

  @override
  String get feedbackExampleSeeLocation => 'see my location on the map';

  @override
  String get feedbackExampleSoThat => ' so that I can ';

  @override
  String get feedbackExampleNavigate => 'navigate easily';

  @override
  String get feedbackExampleEnd => '.”';

  @override
  String get feedbackHint => 'What happened?\nWhat did you expect?\nUser Story';

  @override
  String get feedbackNotConfigured =>
      'Feedback isn\'t set up in this build — no recipient key was configured.';

  @override
  String get feedbackAnonymous =>
      'You are not signed in, so this report is sent from an anonymous identity.';

  @override
  String get feedbackSending => 'Sending…';

  @override
  String get feedbackScreenshot => 'Screenshot';

  @override
  String get sendAlphaFeedback => 'Send alpha feedback';

  @override
  String get tripDetailTitle => 'Trip';

  @override
  String get tripDuration => 'Duration';

  @override
  String get tripRecordedPoints => 'Recorded points';

  @override
  String get tripExportGpx => 'Export GPX';

  @override
  String get tripDelete => 'Delete trip';

  @override
  String tripGpxExported(String path) {
    return 'GPX exported to $path';
  }

  @override
  String get tripGpxClipboardFallback =>
      'Saved to the clipboard (file export unavailable)';

  @override
  String get tripGpxCopied => 'GPX copied to the clipboard';

  @override
  String get tripMissing => 'This trip is no longer available';

  @override
  String get tripsEmptyRecordingOff =>
      'No trips recorded yet. Turn recording on to save the routes you navigate.';

  @override
  String get tripsEmpty =>
      'No trips yet. Start navigation and your route is recorded here.';

  @override
  String get tripsRecordingOffTitle => 'Trip recording is off';

  @override
  String get tripsRecordingOffBody =>
      'New trips are not saved. Turn recording back on to keep the routes you navigate.';

  @override
  String get tripsRecordingEnable => 'Turn on trip recording';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateReadyBody(String version) {
    return 'OpenMaps $version is ready to install';
  }

  @override
  String get updateRequired => 'Required';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateDownloading => 'Downloading the update…';

  @override
  String get updateLater => 'Later';

  @override
  String get updateInstalling => 'Installing…';

  @override
  String get resetToDefaults => 'Reset to defaults';

  @override
  String get cycleOptionBike => 'Bike';

  @override
  String get cycleOptionType => 'Type';

  @override
  String get cycleOptionHills => 'Hills';

  @override
  String get weightAvoid => 'Avoid';

  @override
  String get weightPrefer => 'Prefer';

  @override
  String get cycleOptionAvoidBadSurfaces => 'Avoid bad surfaces';

  @override
  String get cycleOptionRoads => 'Roads';

  @override
  String get weightPaths => 'Paths';

  @override
  String get cycleOptionSpeed => 'Speed';

  @override
  String get cycleOptionAvoidEdges => 'Avoid edges';

  @override
  String get cycleOptionAvoidEdgesSubtitle => 'Skip dead-end roads';

  @override
  String get walkOptionWalking => 'Walking';

  @override
  String get walkOptionSpeed => 'Walking Speed';

  @override
  String get walkOptionLit => 'Use Lit Streets';

  @override
  String get walkOptionHills => 'Use Hills';

  @override
  String get walkOptionMaxHiking => 'Maximum Hiking Difficulty';

  @override
  String get walkOptionPedestrianType => 'Pedestrian Type';

  @override
  String get walkTooltipSpeed =>
      'Sets the ETA, not the route. Default 5.1 km/h; wheelchair 4.0.';

  @override
  String get walkTooltipLit =>
      'After-dark preference. 0 ignores lighting; 1 avoids unlit streets.';

  @override
  String get walkTooltipHills =>
      'Climb preference. 0 avoids hills; 1 takes the shorter hilly path.';

  @override
  String get walkTooltipHiking =>
      'Roughest OSM trail grade allowed (sac_scale 0–6); 5 = demanding hiking.';

  @override
  String get walkTooltipType =>
      'Routing profile: Foot, Wheelchair (step-free, slower) or Blind (extra crossing cues).';

  @override
  String walkWillingness(String value) {
    return '$value willingness';
  }

  @override
  String walkDifficulty(String value) {
    return '$value difficulty';
  }

  @override
  String minutesEarly(int minutes) {
    return '$minutes min early';
  }

  @override
  String minutesLate(int minutes) {
    return '$minutes min late';
  }

  @override
  String get transitCancelled => 'Cancelled';

  @override
  String get transitOnTime => 'On time';

  @override
  String get transitScheduled => 'Scheduled';

  @override
  String get transitNow => 'now';

  @override
  String transitMinAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String transitInMin(int minutes) {
    return 'in $minutes min';
  }

  @override
  String get transitLeaveNow => 'Leave now';

  @override
  String get transitDepartAt => 'Depart at';

  @override
  String get transitArriveBy => 'Arrive by';

  @override
  String get transitChooseTime => 'Choose a time';

  @override
  String get transitPreviousMonth => 'Previous month';

  @override
  String get transitNextMonth => 'Next month';

  @override
  String get transitSet => 'Set';

  @override
  String get transitTime => 'Time';

  @override
  String get transitEarlier => 'Earlier';

  @override
  String get transitLater => 'Later';

  @override
  String get transitPrefer => 'Prefer';

  @override
  String get transitRoute => 'Route';

  @override
  String get transitFewerTransfers => 'Fewer transfers';

  @override
  String get transitLessWalking => 'Less walking';

  @override
  String get transitBikeToStop => 'Bike to stop';

  @override
  String get transitBikeFromStop => 'Bike from stop';

  @override
  String get transitMaxBikeToStop => 'Max bike time to stop';

  @override
  String get transitMaxBikeFromStop => 'Max bike time from stop';

  @override
  String get transitMaxBikeBody =>
      'The longest you will bike to or from a transit stop. Longer lets the planner pick a farther stop.';

  @override
  String get transitUpTo => 'Up to';

  @override
  String transitMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get transitLessTime => 'Less time';

  @override
  String get transitMoreTime => 'More time';

  @override
  String get couldNotFindJourney => 'Could not find a journey';

  @override
  String get noJourneysFound => 'No journeys found for this time.';

  @override
  String transitDeparturesFrom(String stop) {
    return 'From $stop';
  }

  @override
  String get couldNotLoadDepartures => 'Could not load departures';

  @override
  String get noMoreDepartures => 'No more departures today';

  @override
  String get transitDeparting => 'Departing';

  @override
  String transitDeparts(String time) {
    return 'Departs $time';
  }

  @override
  String transitWait(String duration) {
    return 'Wait $duration';
  }

  @override
  String transitToHeadsign(String headsign) {
    return 'to $headsign';
  }

  @override
  String transitStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get transitCurrentPosition => 'Current position';

  @override
  String platformTrack(String track) {
    return 'Platform $track';
  }

  @override
  String transitToDestination(String destination) {
    return 'to $destination';
  }

  @override
  String get noDeparturesForStop => 'No departures found for this stop';

  @override
  String get earlierDepartures => 'Earlier departures';

  @override
  String get laterDepartures => 'Later departures';

  @override
  String get backToDepartures => 'Back to departures';

  @override
  String get couldNotLoadTrain => 'Could not load the train';

  @override
  String get transitMonthJanuary => 'January';

  @override
  String get transitMonthFebruary => 'February';

  @override
  String get transitMonthMarch => 'March';

  @override
  String get transitMonthApril => 'April';

  @override
  String get transitMonthMay => 'May';

  @override
  String get transitMonthJune => 'June';

  @override
  String get transitMonthJuly => 'July';

  @override
  String get transitMonthAugust => 'August';

  @override
  String get transitMonthSeptember => 'September';

  @override
  String get transitMonthOctober => 'October';

  @override
  String get transitMonthNovember => 'November';

  @override
  String get transitMonthDecember => 'December';

  @override
  String get transitWeekdayMon => 'M';

  @override
  String get transitWeekdayTue => 'T';

  @override
  String get transitWeekdayWed => 'W';

  @override
  String get transitWeekdayThu => 'T';

  @override
  String get transitWeekdayFri => 'F';

  @override
  String get transitWeekdaySat => 'S';

  @override
  String get transitWeekdaySun => 'S';

  @override
  String get placeOpeningHours => 'Opening hours';

  @override
  String get placeEveryDay => 'Every day';

  @override
  String get placeOpen24Hours => 'Open 24 hours';

  @override
  String get photosEmpty => 'No photos yet';

  @override
  String get photoFromOsm => 'Photo from OpenStreetMap';

  @override
  String get photoUnavailable => 'Photo unavailable';

  @override
  String osmTagsTitle(int count) {
    return 'OpenStreetMap tags ($count)';
  }

  @override
  String get paymentSection => 'Payment';

  @override
  String get paymentNotListed => 'Payment options not listed';

  @override
  String paymentNotAccepted(String methods) {
    return 'Not accepted: $methods';
  }

  @override
  String get paymentCards => 'Cards';

  @override
  String get paymentCreditCards => 'Credit cards';

  @override
  String get paymentDebitCards => 'Debit cards';

  @override
  String paymentOnly(String name) {
    return '$name (only)';
  }

  @override
  String get catBar => 'Bars';

  @override
  String get catBiergarten => 'Biergarten';

  @override
  String get catCafe => 'Cafes';

  @override
  String get catFastFood => 'Fast food';

  @override
  String get catFoodCourt => 'Food court';

  @override
  String get catIceCream => 'Ice cream';

  @override
  String get catPub => 'Pubs';

  @override
  String get catRestaurant => 'Restaurants';

  @override
  String get catBicycleParking => 'Bicycle parking';

  @override
  String get catBicycleRepairStation => 'Bicycle repair station';

  @override
  String get catBicycleRental => 'Bicycle rental';

  @override
  String get catBicycleWash => 'Bicycle wash';

  @override
  String get catBoatRental => 'Boat rental';

  @override
  String get catBoatSharing => 'Boat sharing';

  @override
  String get catBoatStorage => 'Boat storage';

  @override
  String get catBusStation => 'Bus station';

  @override
  String get catCarRental => 'Car rental';

  @override
  String get catCarSharing => 'Car sharing';

  @override
  String get catCarWash => 'Car wash';

  @override
  String get catChargingStation => 'Charging station';

  @override
  String get catCompressedAir => 'Compressed air';

  @override
  String get catDriverTraining => 'Driver training';

  @override
  String get catFerryTerminal => 'Ferry terminal';

  @override
  String get catFuel => 'Gas stations';

  @override
  String get catGritBin => 'Grit bin';

  @override
  String get catMotorcycleParking => 'Motorcycle parking';

  @override
  String get catParking => 'Parking';

  @override
  String get catParkingEntrance => 'Parking entrance';

  @override
  String get catParkingSpace => 'Parking space';

  @override
  String get catTaxi => 'Taxi';

  @override
  String get catVehicleInspection => 'Vehicle inspection';

  @override
  String get catWeighbridge => 'Weighbridge';

  @override
  String get catBbq => 'BBQ';

  @override
  String get catBench => 'Benches';

  @override
  String get catCheckIn => 'Check-in';

  @override
  String get catDogToilet => 'Dog toilet';

  @override
  String get catDressingRoom => 'Dressing room';

  @override
  String get catDrinkingWater => 'Water fountain';

  @override
  String get catGiveBox => 'Give box';

  @override
  String get catLounge => 'Lounge';

  @override
  String get catMailroom => 'Mailroom';

  @override
  String get catParcelLocker => 'Parcel locker';

  @override
  String get catShelter => 'Shelter';

  @override
  String get catShower => 'Shower';

  @override
  String get catTelephone => 'Telephone';

  @override
  String get catToilets => 'Toilets';

  @override
  String get catWaterPoint => 'Water point';

  @override
  String get catWateringPlace => 'Watering place';

  @override
  String get catGrocery => 'Groceries';

  @override
  String get catPark => 'Parks';

  @override
  String get catHotel => 'Hotels';

  @override
  String get catCollege => 'College';

  @override
  String get catDancingSchool => 'Dancing school';

  @override
  String get catDrivingSchool => 'Driving school';

  @override
  String get catFirstAidSchool => 'First aid school';

  @override
  String get catKindergarten => 'Kindergarten';

  @override
  String get catLanguageSchool => 'Language school';

  @override
  String get catLibrary => 'Library';

  @override
  String get catMusicSchool => 'Music school';

  @override
  String get catResearchInstitute => 'Research institute';

  @override
  String get catSchool => 'School';

  @override
  String get catSurfSchool => 'Surf school';

  @override
  String get catToyLibrary => 'Toy library';

  @override
  String get catTrafficPark => 'Traffic park';

  @override
  String get catTraining => 'Training';

  @override
  String get catUniversity => 'University';

  @override
  String get catClinic => 'Clinic';

  @override
  String get catDentist => 'Dentist';

  @override
  String get catDoctors => 'Doctors';

  @override
  String get catHospital => 'Hospital';

  @override
  String get catNursingHome => 'Nursing home';

  @override
  String get catPharmacy => 'Pharmacy';

  @override
  String get catSocialFacility => 'Social facility';

  @override
  String get catVeterinary => 'Veterinary';

  @override
  String get catAtm => 'ATM';

  @override
  String get catBank => 'Banks';

  @override
  String get catBureauDeChange => 'Bureau de change';

  @override
  String get catMoneyTransfer => 'Money transfer';

  @override
  String get catPaymentCentre => 'Payment centre';

  @override
  String get catPaymentTerminal => 'Payment terminal';

  @override
  String get catArtsCentre => 'Arts centre';

  @override
  String get catCasino => 'Casino';

  @override
  String get catCinema => 'Cinema';

  @override
  String get catCommunityCentre => 'Community centre';

  @override
  String get catConferenceCentre => 'Conference centre';

  @override
  String get catEventsVenue => 'Events venue';

  @override
  String get catExhibitionCentre => 'Exhibition centre';

  @override
  String get catFountain => 'Fountains';

  @override
  String get catGambling => 'Gambling';

  @override
  String get catMusicVenue => 'Music venue';

  @override
  String get catNightclub => 'Nightclub';

  @override
  String get catPlanetarium => 'Planetarium';

  @override
  String get catPublicBookcase => 'Public bookcase';

  @override
  String get catSocialCentre => 'Social centre';

  @override
  String get catStage => 'Stage';

  @override
  String get catStudio => 'Studio';

  @override
  String get catTheatre => 'Theatre';

  @override
  String get catCourthouse => 'Courthouse';

  @override
  String get catFireStation => 'Fire station';

  @override
  String get catPolice => 'Police';

  @override
  String get catPostBox => 'Post box';

  @override
  String get catPostDepot => 'Post depot';

  @override
  String get catPostOffice => 'Post office';

  @override
  String get catPrison => 'Prison';

  @override
  String get catRangerStation => 'Ranger station';

  @override
  String get catTownhall => 'Town hall';

  @override
  String get catRecycling => 'Recycling';

  @override
  String get catSanitaryDumpStation => 'Sanitary dump station';

  @override
  String get catWasteBasket => 'Waste basket';

  @override
  String get catWasteDisposal => 'Waste disposal';

  @override
  String get catWasteTransferStation => 'Waste transfer station';

  @override
  String get catAnimalBoarding => 'Animal boarding';

  @override
  String get catAnimalShelter => 'Animal shelter';

  @override
  String get catAnimalTraining => 'Animal training';

  @override
  String get catBakingOven => 'Baking oven';

  @override
  String get catClock => 'Clock';

  @override
  String get catCrematorium => 'Crematorium';

  @override
  String get catDiveCentre => 'Dive centre';

  @override
  String get catFuneralHall => 'Funeral hall';

  @override
  String get catGraveYard => 'Grave yard';

  @override
  String get catHuntingStand => 'Hunting stand';

  @override
  String get catHydrant => 'Hydrant';

  @override
  String get catInternetCafe => 'Internet cafe';

  @override
  String get catKitchen => 'Kitchen';

  @override
  String get catKneippWaterCure => 'Kneipp water cure';

  @override
  String get catLounger => 'Lounger';

  @override
  String get catMarketplace => 'Marketplace';

  @override
  String get catMonastery => 'Monastery';

  @override
  String get catMortuary => 'Mortuary';

  @override
  String get catPhotoBooth => 'Photo booth';

  @override
  String get catPlaceOfWorship => 'Place of worship';

  @override
  String get catPublicBath => 'Public bath';

  @override
  String get catVendingMachine => 'Vending machine';

  @override
  String get catGroupSustenance => 'Sustenance';

  @override
  String get catGroupEducation => 'Education';

  @override
  String get catGroupTransportation => 'Transportation';

  @override
  String get catGroupFinancial => 'Financial';

  @override
  String get catGroupHealthcare => 'Healthcare';

  @override
  String get catGroupEntertainmentCulture => 'Entertainment & culture';

  @override
  String get catGroupPublicService => 'Public service';

  @override
  String get catGroupFacilities => 'Facilities';

  @override
  String get catGroupWasteManagement => 'Waste management';

  @override
  String get catGroupOtherAmenities => 'Other amenities';

  @override
  String get catGroupShopsLeisure => 'Shops & leisure';

  @override
  String get transitModeBike => 'Bike';

  @override
  String get transitModeCar => 'Car';

  @override
  String get transitModeBus => 'Bus';

  @override
  String get transitModeCoach => 'Coach';

  @override
  String get transitModeTrolleybus => 'Trolleybus';

  @override
  String get transitModeTram => 'Tram';

  @override
  String get transitModeSubway => 'Subway';

  @override
  String get transitModeTrain => 'Train';

  @override
  String get transitModeRegionalTrain => 'Regional train';

  @override
  String get transitModeHighSpeedTrain => 'High-speed train';

  @override
  String get transitModeLongDistanceTrain => 'Long-distance train';

  @override
  String get transitModeNightTrain => 'Night train';

  @override
  String get transitModeSuburbanTrain => 'Suburban train';

  @override
  String get transitModeFerry => 'Ferry';

  @override
  String get transitModeCableCar => 'Cable car';

  @override
  String get transitModeAerialLift => 'Aerial lift';

  @override
  String get transitModeFunicular => 'Funicular';

  @override
  String get transitModeMonorail => 'Monorail';

  @override
  String get pedestrianFoot => 'Foot';

  @override
  String get pedestrianWheelchair => 'Wheelchair';

  @override
  String get pedestrianBlind => 'Blind';

  @override
  String get bicycleRoad => 'Road';

  @override
  String get bicycleHybrid => 'Hybrid';

  @override
  String get bicycleCross => 'Cross';

  @override
  String get bicycleMountain => 'Mountain';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get hoursClosed => 'Closed';

  @override
  String get hours24 => '24 hours';

  @override
  String get free => 'Free';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentCoins => 'Coins';

  @override
  String get paymentBanknotes => 'Banknotes';

  @override
  String get paymentCheque => 'Cheque';

  @override
  String get paymentContactless => 'Contactless';

  @override
  String get paymentQrCode => 'QR code';

  @override
  String get paymentMembershipCard => 'Membership card';

  @override
  String get paymentElectronicPurse => 'Electronic purse';

  @override
  String get paymentStoredValueCard => 'Stored-value card';

  @override
  String get paymentFuelCards => 'Fuel cards';

  @override
  String get voiceSearch => 'Voice search';

  @override
  String get assistantListening => 'Listening…';

  @override
  String get assistantThinking => 'Thinking…';

  @override
  String get assistantSpeaking => 'Speaking…';

  @override
  String assistantRunningTool(String name) {
    return 'Running $name…';
  }

  @override
  String get assistantTypeHint => 'Type a request';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantError => 'The assistant is unavailable';

  @override
  String get assistantProviderMissing =>
      'Add an inference provider in Settings to use the voice assistant.';

  @override
  String get assistantOpenSettings => 'Open settings';

  @override
  String get assistantMicStart => 'Speak';

  @override
  String get assistantMicStop => 'Stop listening';

  @override
  String get assistantVoiceUnavailable =>
      'Voice input is not available here — type instead.';

  @override
  String get assistantSetUpVoice => 'Set up voice';

  @override
  String get settingsAiVoiceModel => 'Voice model';

  @override
  String get speechModelTitle => 'Offline voice model';

  @override
  String get speechModelIntro =>
      'Speech is transcribed on this device, so nothing you say leaves the phone. Only the transcribed text is sent to your inference provider.';

  @override
  String get speechModelNotInstalled => 'Not installed';

  @override
  String get speechModelInstalled => 'Installed';

  @override
  String get speechModelCredit => 'Fluid Speech Mini by FluidVoice · CC BY 4.0';

  @override
  String get speechKindRuntime => 'Speech engine';

  @override
  String get speechKindMicrophone => 'Microphone access';

  @override
  String get speechKindStorage => 'Storage space';

  @override
  String get speechKindNetwork => 'Download source';

  @override
  String get speechKindModel => 'Model file';

  @override
  String get speechStatePass => 'Ready';

  @override
  String get speechStateWarn => 'Unavailable';

  @override
  String get speechStateFail => 'Missing';

  @override
  String get speechStateUnknown => 'Unknown';

  @override
  String get speechMicrophoneDenied => 'Not granted';

  @override
  String speechStorageFree(String size) {
    return '$size free';
  }

  @override
  String speechStorageNeeded(String size) {
    return '$size needed';
  }

  @override
  String get speechRuntimeMissingNote =>
      'This build has no on-device speech engine yet, so voice input cannot run. You can still download the model so it is ready.';

  @override
  String get speechDownload => 'Download model';

  @override
  String get speechResume => 'Resume download';

  @override
  String get speechCancel => 'Cancel download';

  @override
  String get speechRemove => 'Remove model';

  @override
  String get speechDownloading => 'Downloading…';

  @override
  String speechProgress(String received, String total) {
    return '$received of $total';
  }

  @override
  String get settingsAiSection => 'AI assistant';

  @override
  String get settingsAiProvider => 'Inference provider';

  @override
  String get settingsAiProviderNotConfigured => 'Not configured';

  @override
  String settingsAiProviderSummary(String model, String host) {
    return '$model · $host';
  }

  @override
  String get settingsAiVoiceSearch => 'Voice search';

  @override
  String get settingsAiVoiceSearchSubtitle =>
      'Tap the microphone in the search bar and talk: the assistant can search and drive the map for you.';

  @override
  String get settingsAiProviderIntro =>
      'Point the assistant at any OpenAI-compatible chat endpoint. Enter its base URL, the model id and, if it needs one, an API key.';

  @override
  String get settingsAiBaseUrl => 'Base URL';

  @override
  String get settingsAiBaseUrlHint => 'https://api.example.com/v1';

  @override
  String get settingsAiModel => 'Model';

  @override
  String get settingsAiModelHint => 'gpt-4o-mini';

  @override
  String get settingsAiApiKey => 'API key';

  @override
  String get settingsAiApiKeyHint => 'Optional';

  @override
  String get settingsAiSystemPrompt => 'System prompt';

  @override
  String get settingsAiSystemPromptHint =>
      'Optional instructions for the assistant';

  @override
  String get settingsAiSaved => 'Inference provider saved';
}
