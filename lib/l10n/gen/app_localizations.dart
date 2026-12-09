import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('pl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get appTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uses your device language when it is supported'**
  String get languageSystemSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageGerman;

  /// No description provided for @languagePolish.
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get languagePolish;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Camelus Maps'**
  String get onboardingWelcome;

  /// No description provided for @onboardingTagline.
  ///
  /// In en, this message translates to:
  /// **'A private, open map for exploring the places around you.'**
  String get onboardingTagline;

  /// No description provided for @onboardingAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept & continue'**
  String get onboardingAccept;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationBody.
  ///
  /// In en, this message translates to:
  /// **'See your area on the map, search for places and get turn-by-turn directions.'**
  String get onboardingLocationBody;

  /// No description provided for @onboardingLocationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your location stays on your device.'**
  String get onboardingLocationPrivacy;

  /// No description provided for @onboardingAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location & continue'**
  String get onboardingAllowLocation;

  /// No description provided for @onboardingNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotNow;

  /// No description provided for @onboardingLegalPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you accept our '**
  String get onboardingLegalPrefix;

  /// No description provided for @onboardingLegalAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get onboardingLegalAnd;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacy;

  /// No description provided for @searchHere.
  ///
  /// In en, this message translates to:
  /// **'Search here'**
  String get searchHere;

  /// No description provided for @voiceSearchComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Voice search (coming soon)'**
  String get voiceSearchComingSoon;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @layers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get layers;

  /// No description provided for @compassNorthUpFollowing.
  ///
  /// In en, this message translates to:
  /// **'North up — tap to follow the direction you face'**
  String get compassNorthUpFollowing;

  /// No description provided for @compassDirectionUp.
  ///
  /// In en, this message translates to:
  /// **'Direction up — tap to keep north up'**
  String get compassDirectionUp;

  /// No description provided for @compassResetBearing.
  ///
  /// In en, this message translates to:
  /// **'Reset bearing'**
  String get compassResetBearing;

  /// No description provided for @locationUnavailableLastKnown.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable — showing your last known location'**
  String get locationUnavailableLastKnown;

  /// No description provided for @followingLocation.
  ///
  /// In en, this message translates to:
  /// **'Following your location'**
  String get followingLocation;

  /// No description provided for @showMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Show my location'**
  String get showMyLocation;

  /// No description provided for @chooseCategories.
  ///
  /// In en, this message translates to:
  /// **'Choose categories'**
  String get chooseCategories;

  /// No description provided for @mapType.
  ///
  /// In en, this message translates to:
  /// **'Map type'**
  String get mapType;

  /// No description provided for @mapStyleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get mapStyleDefault;

  /// No description provided for @mapStyleSatellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get mapStyleSatellite;

  /// No description provided for @mapStyleTerrain.
  ///
  /// In en, this message translates to:
  /// **'Terrain'**
  String get mapStyleTerrain;

  /// No description provided for @traffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get traffic;

  /// No description provided for @trafficSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Realtime conditions overlay'**
  String get trafficSubtitle;

  /// No description provided for @trafficOverlay.
  ///
  /// In en, this message translates to:
  /// **'Traffic overlay'**
  String get trafficOverlay;

  /// No description provided for @searchThisArea.
  ///
  /// In en, this message translates to:
  /// **'Search this area'**
  String get searchThisArea;

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @couldNotLoadPlaces.
  ///
  /// In en, this message translates to:
  /// **'Could not load places'**
  String get couldNotLoadPlaces;

  /// No description provided for @noPlacesFoundWithin.
  ///
  /// In en, this message translates to:
  /// **'No places found within {limit}'**
  String noPlacesFoundWithin(String limit);

  /// No description provided for @tapToSearchNearbyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to search nearby · long press to pin to the top ({pinned}/{max})'**
  String tapToSearchNearbyHint(int pinned, int max);

  /// No description provided for @pinLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can pin up to {max} categories'**
  String pinLimitReached(int max);

  /// No description provided for @categoryPinned.
  ///
  /// In en, this message translates to:
  /// **'{category} pinned'**
  String categoryPinned(String category);

  /// No description provided for @categoryUnpinned.
  ///
  /// In en, this message translates to:
  /// **'{category} unpinned'**
  String categoryUnpinned(String category);

  /// No description provided for @setHome.
  ///
  /// In en, this message translates to:
  /// **'Set home'**
  String get setHome;

  /// No description provided for @setWork.
  ///
  /// In en, this message translates to:
  /// **'Set work'**
  String get setWork;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @searchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search is unavailable right now.'**
  String get searchUnavailable;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get showOnMap;

  /// No description provided for @noRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'No recent searches yet'**
  String get noRecentSearches;

  /// No description provided for @savedHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get savedHome;

  /// No description provided for @savedWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get savedWork;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @removeNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeNamed(String name);

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @clearRecents.
  ///
  /// In en, this message translates to:
  /// **'Clear recents'**
  String get clearRecents;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @removeFromRecent.
  ///
  /// In en, this message translates to:
  /// **'Remove from recent'**
  String get removeFromRecent;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabContribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get tabContribute;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @recentTrips.
  ///
  /// In en, this message translates to:
  /// **'Recent trips'**
  String get recentTrips;

  /// No description provided for @savedPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedPlacesTitle;

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlaces;

  /// No description provided for @loadingSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Loading saved places…'**
  String get loadingSavedPlaces;

  /// No description provided for @couldNotLoadSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved places'**
  String get couldNotLoadSavedPlaces;

  /// No description provided for @noSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get noSavedPlaces;

  /// No description provided for @contributionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contributions are not available yet'**
  String get contributionsUnavailable;

  /// No description provided for @contributionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Place suggestions and edits come later'**
  String get contributionsSubtitle;

  /// No description provided for @mapSurfacePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Map surface (Mapbox lands in M2)'**
  String get mapSurfacePlaceholder;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get offlineMessage;

  /// No description provided for @unsupportedCategoryProvider.
  ///
  /// In en, this message translates to:
  /// **'This search provider can\'t browse that category. Pick another provider in Settings.'**
  String get unsupportedCategoryProvider;

  /// No description provided for @friendReviewPlaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String friendReviewPlaces(int count);

  /// No description provided for @friendReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s review'**
  String get friendReviewLabel;

  /// No description provided for @friendReviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s reviews'**
  String get friendReviewsLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReview;

  /// No description provided for @freeOfCharge.
  ///
  /// In en, this message translates to:
  /// **'Free of charge'**
  String get freeOfCharge;

  /// No description provided for @priceTooltip.
  ///
  /// In en, this message translates to:
  /// **'{short} · about {value} per person'**
  String priceTooltip(String short, String value);

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @tabDepartures.
  ///
  /// In en, this message translates to:
  /// **'Departures'**
  String get tabDepartures;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get tabReviews;

  /// No description provided for @tabPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get tabPhotos;

  /// No description provided for @copyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get copyAddress;

  /// No description provided for @wheelchairAccessible.
  ///
  /// In en, this message translates to:
  /// **'Wheelchair accessible'**
  String get wheelchairAccessible;

  /// No description provided for @notWheelchairAccessible.
  ///
  /// In en, this message translates to:
  /// **'Not wheelchair accessible'**
  String get notWheelchairAccessible;

  /// No description provided for @noMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'No more details yet'**
  String get noMoreDetails;

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get removed;

  /// No description provided for @addressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get addressCopied;

  /// No description provided for @noDialler.
  ///
  /// In en, this message translates to:
  /// **'No dialler available'**
  String get noDialler;

  /// No description provided for @noEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No e-mail app available'**
  String get noEmailApp;

  /// No description provided for @noBrowser.
  ///
  /// In en, this message translates to:
  /// **'No browser available'**
  String get noBrowser;

  /// No description provided for @shareTextCopied.
  ///
  /// In en, this message translates to:
  /// **'Share text copied'**
  String get shareTextCopied;

  /// No description provided for @takeawayAvailable.
  ///
  /// In en, this message translates to:
  /// **'Takeaway available'**
  String get takeawayAvailable;

  /// No description provided for @takeawayOnly.
  ///
  /// In en, this message translates to:
  /// **'Takeaway only'**
  String get takeawayOnly;

  /// No description provided for @noTakeaway.
  ///
  /// In en, this message translates to:
  /// **'No takeaway'**
  String get noTakeaway;

  /// No description provided for @takeawayNamed.
  ///
  /// In en, this message translates to:
  /// **'Takeaway: {value}'**
  String takeawayNamed(String value);

  /// No description provided for @pickTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press the map to set the {target}.'**
  String pickTargetHint(String target);

  /// No description provided for @modeCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get modeCycle;

  /// No description provided for @modeTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get modeTransit;

  /// No description provided for @modeWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get modeWalk;

  /// No description provided for @modeDrive.
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get modeDrive;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @simulateGuidance.
  ///
  /// In en, this message translates to:
  /// **'Simulate guidance'**
  String get simulateGuidance;

  /// No description provided for @couldNotFindRoute.
  ///
  /// In en, this message translates to:
  /// **'Could not find a route'**
  String get couldNotFindRoute;

  /// No description provided for @arrivesAt.
  ///
  /// In en, this message translates to:
  /// **'Arrives {time}'**
  String arrivesAt(String time);

  /// No description provided for @routeNumbered.
  ///
  /// In en, this message translates to:
  /// **'Route {number} · {duration}'**
  String routeNumbered(int number, String duration);

  /// No description provided for @endpointStart.
  ///
  /// In en, this message translates to:
  /// **'start'**
  String get endpointStart;

  /// No description provided for @endpointDestination.
  ///
  /// In en, this message translates to:
  /// **'destination'**
  String get endpointDestination;

  /// No description provided for @endpointStop.
  ///
  /// In en, this message translates to:
  /// **'stop'**
  String get endpointStop;

  /// No description provided for @endpointNewStop.
  ///
  /// In en, this message translates to:
  /// **'new stop'**
  String get endpointNewStop;

  /// No description provided for @chooseStart.
  ///
  /// In en, this message translates to:
  /// **'Choose a start'**
  String get chooseStart;

  /// No description provided for @chooseDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination'**
  String get chooseDestination;

  /// No description provided for @addStop.
  ///
  /// In en, this message translates to:
  /// **'Add a stop'**
  String get addStop;

  /// No description provided for @changeStop.
  ///
  /// In en, this message translates to:
  /// **'Change stop'**
  String get changeStop;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get yourLocation;

  /// No description provided for @chooseOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose on map'**
  String get chooseOnMap;

  /// No description provided for @longPressMap.
  ///
  /// In en, this message translates to:
  /// **'Long-press the map'**
  String get longPressMap;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @exitDirections.
  ///
  /// In en, this message translates to:
  /// **'Exit directions'**
  String get exitDirections;

  /// No description provided for @routeOptions.
  ///
  /// In en, this message translates to:
  /// **'Route options'**
  String get routeOptions;

  /// No description provided for @swapStartDestination.
  ///
  /// In en, this message translates to:
  /// **'Swap start and destination'**
  String get swapStartDestination;

  /// No description provided for @clearRoute.
  ///
  /// In en, this message translates to:
  /// **'Clear route'**
  String get clearRoute;

  /// No description provided for @removeStop.
  ///
  /// In en, this message translates to:
  /// **'Remove stop'**
  String get removeStop;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @tripComplete.
  ///
  /// In en, this message translates to:
  /// **'Trip complete'**
  String get tripComplete;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get locationUnavailable;

  /// No description provided for @routeOverview.
  ///
  /// In en, this message translates to:
  /// **'Route overview'**
  String get routeOverview;

  /// No description provided for @recenter.
  ///
  /// In en, this message translates to:
  /// **'Re-center'**
  String get recenter;

  /// No description provided for @searchAlongRoute.
  ///
  /// In en, this message translates to:
  /// **'Search along route'**
  String get searchAlongRoute;

  /// No description provided for @showTrafficOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show traffic on map'**
  String get showTrafficOnMap;

  /// No description provided for @showSatelliteMap.
  ///
  /// In en, this message translates to:
  /// **'Show satellite map'**
  String get showSatelliteMap;

  /// No description provided for @youHaveArrived.
  ///
  /// In en, this message translates to:
  /// **'You have arrived'**
  String get youHaveArrived;

  /// No description provided for @rerouting.
  ///
  /// In en, this message translates to:
  /// **'Rerouting…'**
  String get rerouting;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrived;

  /// No description provided for @walkTo.
  ///
  /// In en, this message translates to:
  /// **'Walk to {destination}'**
  String walkTo(String destination);

  /// No description provided for @yourDestination.
  ///
  /// In en, this message translates to:
  /// **'your destination'**
  String get yourDestination;

  /// No description provided for @getOffAt.
  ///
  /// In en, this message translates to:
  /// **'Get off at {stop}'**
  String getOffAt(String stop);

  /// No description provided for @rideTo.
  ///
  /// In en, this message translates to:
  /// **'Ride to {stop}'**
  String rideTo(String stop);

  /// No description provided for @boardLineTo.
  ///
  /// In en, this message translates to:
  /// **'Board {line} to {headsign}'**
  String boardLineTo(String line, String headsign);

  /// No description provided for @statDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get statDistance;

  /// No description provided for @statSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get statSpeed;

  /// No description provided for @statToEnd.
  ///
  /// In en, this message translates to:
  /// **'To end'**
  String get statToEnd;

  /// No description provided for @statAverageSpeed.
  ///
  /// In en, this message translates to:
  /// **'Average speed'**
  String get statAverageSpeed;

  /// No description provided for @statElapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get statElapsed;

  /// No description provided for @statTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get statTimeLeft;

  /// No description provided for @statArrives.
  ///
  /// In en, this message translates to:
  /// **'Arrives'**
  String get statArrives;

  /// No description provided for @statTotalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get statTotalDistance;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @transitToGo.
  ///
  /// In en, this message translates to:
  /// **'Public transport • {value} {unit} to go'**
  String transitToGo(String value, String unit);

  /// No description provided for @atDestination.
  ///
  /// In en, this message translates to:
  /// **'at {destination}'**
  String atDestination(String destination);

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get settingsNotSignedIn;

  /// No description provided for @settingsSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share your live location'**
  String get settingsSignInSubtitle;

  /// No description provided for @settingsSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsSignedIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get signedOut;

  /// No description provided for @settingsDistanceUnits.
  ///
  /// In en, this message translates to:
  /// **'Distance units'**
  String get settingsDistanceUnits;

  /// No description provided for @unitMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get unitMetric;

  /// No description provided for @unitImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial'**
  String get unitImperial;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsSearchProvider.
  ///
  /// In en, this message translates to:
  /// **'Search provider'**
  String get settingsSearchProvider;

  /// No description provided for @settingsMapboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mapbox Geocoding and Search Box'**
  String get settingsMapboxSubtitle;

  /// No description provided for @settingsMapboxNoToken.
  ///
  /// In en, this message translates to:
  /// **'Needs an access token — OpenStreetMap is used instead'**
  String get settingsMapboxNoToken;

  /// No description provided for @settingsOsmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photon search and Overpass places (no account)'**
  String get settingsOsmSubtitle;

  /// No description provided for @settingsCamelusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photon, Overpass, Valhalla and transit via camelus.app'**
  String get settingsCamelusSubtitle;

  /// No description provided for @settingsCamelusNoKey.
  ///
  /// In en, this message translates to:
  /// **'Needs an API key — OpenStreetMap is used instead'**
  String get settingsCamelusNoKey;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @settingsPushStatus.
  ///
  /// In en, this message translates to:
  /// **'Push status'**
  String get settingsPushStatus;

  /// No description provided for @settingsPushNoBackend.
  ///
  /// In en, this message translates to:
  /// **'No push backend configured in this build'**
  String get settingsPushNoBackend;

  /// No description provided for @settingsPushNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this platform'**
  String get settingsPushNotSupported;

  /// No description provided for @settingsPushRegisteredFirebase.
  ///
  /// In en, this message translates to:
  /// **'Registered over Firebase'**
  String get settingsPushRegisteredFirebase;

  /// No description provided for @settingsPushPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed in system settings'**
  String get settingsPushPermissionDenied;

  /// No description provided for @settingsPushWaitingServer.
  ///
  /// In en, this message translates to:
  /// **'Registered, waiting for the server (Firebase)'**
  String get settingsPushWaitingServer;

  /// No description provided for @settingsPushNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered yet'**
  String get settingsPushNotRegistered;

  /// No description provided for @settingsTripsToKeep.
  ///
  /// In en, this message translates to:
  /// **'Trips to keep'**
  String get settingsTripsToKeep;

  /// No description provided for @settingsTripsKeepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The oldest recorded trips are deleted automatically'**
  String get settingsTripsKeepSubtitle;

  /// No description provided for @settingsTripsRecordingOff.
  ///
  /// In en, this message translates to:
  /// **'Recording is off — new trips are not saved'**
  String get settingsTripsRecordingOff;

  /// No description provided for @settingsDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settingsDeveloper;

  /// No description provided for @settingsShowOsmTags.
  ///
  /// In en, this message translates to:
  /// **'Show all OpenStreetMap tags'**
  String get settingsShowOsmTags;

  /// No description provided for @settingsShowOsmTagsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'List every raw OSM tag on the place details sheet'**
  String get settingsShowOsmTagsSubtitle;

  /// No description provided for @settingsAppUpdate.
  ///
  /// In en, this message translates to:
  /// **'App update'**
  String get settingsAppUpdate;

  /// No description provided for @settingsVersionCode.
  ///
  /// In en, this message translates to:
  /// **'Version code {code}'**
  String settingsVersionCode(int code);

  /// No description provided for @settingsVersionName.
  ///
  /// In en, this message translates to:
  /// **'{version} ({code})'**
  String settingsVersionName(String version, int code);

  /// No description provided for @settingsInstallingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Installing the update…'**
  String get settingsInstallingUpdate;

  /// No description provided for @settingsInstallLatest.
  ///
  /// In en, this message translates to:
  /// **'Install the latest version now.'**
  String get settingsInstallLatest;

  /// No description provided for @settingsChangesMore.
  ///
  /// In en, this message translates to:
  /// **'{first}  (+{count} more)'**
  String settingsChangesMore(String first, int count);

  /// No description provided for @settingsUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available — {version}'**
  String settingsUpdateAvailable(String version);

  /// No description provided for @settingsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get settingsUpdate;

  /// No description provided for @settingsUpdateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates'**
  String get settingsUpdateCheckFailed;

  /// No description provided for @settingsTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again later.'**
  String get settingsTryAgain;

  /// No description provided for @settingsCheckingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get settingsCheckingUpdates;

  /// No description provided for @settingsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are up to date'**
  String get settingsUpToDate;

  /// No description provided for @settingsCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get settingsCheckUpdates;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsClearRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get settingsClearRecentSearches;

  /// No description provided for @settingsRecentCleared.
  ///
  /// In en, this message translates to:
  /// **'Recent searches cleared'**
  String get settingsRecentCleared;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About OpenMaps'**
  String get settingsAbout;

  /// No description provided for @settingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get settingsOffline;

  /// No description provided for @settingsOfflineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Searches and directions need a connection'**
  String get settingsOfflineSubtitle;

  /// No description provided for @settingsLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegal;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutMapData.
  ///
  /// In en, this message translates to:
  /// **'Map data © Mapbox and OpenStreetMap contributors (ODbL). Search by Mapbox or OpenStreetMap (Photon + Overpass). Routing by Valhalla and public transport by Transitous (transitous.org/sources) or the Camelus map services.'**
  String get aboutMapData;

  /// No description provided for @aboutCamelus.
  ///
  /// In en, this message translates to:
  /// **'Camelus Maps, open map data with social features, built for exploring.'**
  String get aboutCamelus;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @installedVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version'**
  String get installedVersion;

  /// No description provided for @addStopMenu.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get addStopMenu;

  /// No description provided for @openNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// No description provided for @closingSoon.
  ///
  /// In en, this message translates to:
  /// **'Closing soon'**
  String get closingSoon;

  /// No description provided for @openingSoon.
  ///
  /// In en, this message translates to:
  /// **'Opening soon'**
  String get openingSoon;

  /// No description provided for @closedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get closedNow;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes {time}'**
  String closesAt(String time);

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {time}'**
  String opensAt(String time);

  /// No description provided for @hoursNotListed.
  ///
  /// In en, this message translates to:
  /// **'Hours not listed'**
  String get hoursNotListed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
