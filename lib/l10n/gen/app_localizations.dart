import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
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

  /// No description provided for @onboardingAlphaTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the alpha'**
  String get onboardingAlphaTitle;

  /// No description provided for @onboardingAlphaBody.
  ///
  /// In en, this message translates to:
  /// **'Camelus Maps is early alpha software: expect rough edges and the occasional bug. If something goes wrong, tap the red alpha banner in the top-right corner to report it.'**
  String get onboardingAlphaBody;

  /// No description provided for @onboardingAlphaRegionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Currently available in'**
  String get onboardingAlphaRegionsTitle;

  /// No description provided for @onboardingAlphaBannerHint.
  ///
  /// In en, this message translates to:
  /// **'tap to send feedback'**
  String get onboardingAlphaBannerHint;

  /// No description provided for @regionGermany.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get regionGermany;

  /// No description provided for @regionPoland.
  ///
  /// In en, this message translates to:
  /// **'Poland'**
  String get regionPoland;

  /// No description provided for @regionAustria.
  ///
  /// In en, this message translates to:
  /// **'Austria'**
  String get regionAustria;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get onboardingContinue;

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

  /// No description provided for @toward.
  ///
  /// In en, this message translates to:
  /// **'Toward'**
  String get toward;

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

  /// No description provided for @settingsControlServer.
  ///
  /// In en, this message translates to:
  /// **'Control server (MCP)'**
  String get settingsControlServer;

  /// No description provided for @settingsControlServerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let agents and tools drive the app over your network'**
  String get settingsControlServerSubtitle;

  /// No description provided for @settingsControlServerConnect.
  ///
  /// In en, this message translates to:
  /// **'Connection details'**
  String get settingsControlServerConnect;

  /// No description provided for @settingsControlServerConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Address, token and how to connect'**
  String get settingsControlServerConnectSubtitle;

  /// No description provided for @settingsControlServerHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Control server'**
  String get settingsControlServerHelpTitle;

  /// No description provided for @settingsControlServerHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'When on, the app serves two things on ports {port} and {mcpPort}: a JSON-lines control channel (used by the bridge) and an MCP-over-HTTP endpoint. A release build is reachable on your local network; a development build only on this device via ADB.'**
  String settingsControlServerHelpIntro(int port, int mcpPort);

  /// No description provided for @settingsControlServerHelpWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone who can reach these ports can drive the whole app and read its data. Only enable it on a trusted network, and turn it off when you are done.'**
  String get settingsControlServerHelpWarning;

  /// No description provided for @settingsControlServerHelpDeviceAddress.
  ///
  /// In en, this message translates to:
  /// **'Device address'**
  String get settingsControlServerHelpDeviceAddress;

  /// No description provided for @settingsControlServerHelpNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a network'**
  String get settingsControlServerHelpNoNetwork;

  /// No description provided for @settingsControlServerHelpMcpEndpoint.
  ///
  /// In en, this message translates to:
  /// **'MCP endpoint'**
  String get settingsControlServerHelpMcpEndpoint;

  /// No description provided for @settingsControlServerHelpControlPort.
  ///
  /// In en, this message translates to:
  /// **'Control port'**
  String get settingsControlServerHelpControlPort;

  /// No description provided for @settingsControlServerHelpToken.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get settingsControlServerHelpToken;

  /// No description provided for @settingsControlServerHelpTokenDev.
  ///
  /// In en, this message translates to:
  /// **'Not required in development builds'**
  String get settingsControlServerHelpTokenDev;

  /// No description provided for @settingsControlServerHelpMcpClient.
  ///
  /// In en, this message translates to:
  /// **'Add to your MCP client (HTTP)'**
  String get settingsControlServerHelpMcpClient;

  /// No description provided for @settingsControlServerHelpBridge.
  ///
  /// In en, this message translates to:
  /// **'Or run the bridge over the network'**
  String get settingsControlServerHelpBridge;

  /// No description provided for @settingsControlServerHelpAdb.
  ///
  /// In en, this message translates to:
  /// **'Development build (ADB port forward)'**
  String get settingsControlServerHelpAdb;

  /// No description provided for @settingsControlServerCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get settingsControlServerCopy;

  /// No description provided for @settingsControlServerCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get settingsControlServerCopied;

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

  /// No description provided for @addFriendTitle.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriendTitle;

  /// No description provided for @addFriendTabMyCode.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get addFriendTabMyCode;

  /// No description provided for @addFriendTabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get addFriendTabScan;

  /// No description provided for @addFriendSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to show your code'**
  String get addFriendSignInTitle;

  /// No description provided for @addFriendSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Your friends add you by scanning your Nostr public key.'**
  String get addFriendSignInBody;

  /// No description provided for @signInWithNostr.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Nostr'**
  String get signInWithNostr;

  /// No description provided for @addFriendScanHint.
  ///
  /// In en, this message translates to:
  /// **'Let a friend scan this to add you'**
  String get addFriendScanHint;

  /// No description provided for @addFriendPublicKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR PUBLIC KEY'**
  String get addFriendPublicKeyLabel;

  /// No description provided for @addFriendCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy my public key'**
  String get addFriendCopyKey;

  /// No description provided for @addFriendPublicKeyNotice.
  ///
  /// In en, this message translates to:
  /// **'This is your public key — it is safe to share. Your private key never leaves this device.'**
  String get addFriendPublicKeyNotice;

  /// No description provided for @addFriendPublicKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Public key copied'**
  String get addFriendPublicKeyCopied;

  /// No description provided for @addFriendCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at your friend\'s Nostr public key (npub) QR code, or paste the key below.'**
  String get addFriendCameraHint;

  /// No description provided for @addFriendKeyHint.
  ///
  /// In en, this message translates to:
  /// **'npub or hex public key'**
  String get addFriendKeyHint;

  /// No description provided for @addFriendAddThis.
  ///
  /// In en, this message translates to:
  /// **'Add this friend'**
  String get addFriendAddThis;

  /// No description provided for @addFriendErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Scan or paste a Nostr public key.'**
  String get addFriendErrorEmpty;

  /// No description provided for @addFriendErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'That is not a Nostr public key (npub… or 64 hex characters).'**
  String get addFriendErrorInvalid;

  /// No description provided for @addFriendAdded.
  ///
  /// In en, this message translates to:
  /// **'Friend added'**
  String get addFriendAdded;

  /// No description provided for @addFriendCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get addFriendCameraUnavailable;

  /// No description provided for @addFriendCameraUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This device has no usable camera. Paste the npub below instead.'**
  String get addFriendCameraUnavailableBody;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @couldNotLoadYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile'**
  String get couldNotLoadYourProfile;

  /// No description provided for @relaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Relays'**
  String get relaysTitle;

  /// No description provided for @relaysIntro.
  ///
  /// In en, this message translates to:
  /// **'Relays are the servers that carry your Nostr activity. NIP-65 relays can be used for your inbox (reading), your outbox (publishing) or both; DM relays receive your encrypted messages.'**
  String get relaysIntro;

  /// No description provided for @saveRelays.
  ///
  /// In en, this message translates to:
  /// **'Save relays'**
  String get saveRelays;

  /// No description provided for @relaysSaved.
  ///
  /// In en, this message translates to:
  /// **'Relays saved'**
  String get relaysSaved;

  /// No description provided for @couldNotLoadYourRelays.
  ///
  /// In en, this message translates to:
  /// **'Could not load your relays'**
  String get couldNotLoadYourRelays;

  /// No description provided for @friendUpdatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get friendUpdatedJustNow;

  /// No description provided for @friendNotSharing.
  ///
  /// In en, this message translates to:
  /// **'Not sharing right now'**
  String get friendNotSharing;

  /// No description provided for @friendDistanceAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String friendDistanceAway(String distance);

  /// No description provided for @friendAboutMinWalk.
  ///
  /// In en, this message translates to:
  /// **' · About {minutes} min walk'**
  String friendAboutMinWalk(int minutes);

  /// No description provided for @friendSharingUntil.
  ///
  /// In en, this message translates to:
  /// **'Sharing until {time}'**
  String friendSharingUntil(String time);

  /// No description provided for @friendMinLeft.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 min left} other{{minutes} min left}}'**
  String friendMinLeft(int minutes);

  /// No description provided for @friendMessageName.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String friendMessageName(String name);

  /// No description provided for @friendMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Messages are sent as private (end-to-end) Nostr direct messages.'**
  String get friendMessageHint;

  /// No description provided for @friendStoppedSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'This friend has stopped sharing'**
  String get friendStoppedSharingTitle;

  /// No description provided for @friendStoppedSharingBody.
  ///
  /// In en, this message translates to:
  /// **'Their location is no longer visible.'**
  String get friendStoppedSharingBody;

  /// No description provided for @friendLiveLocationCategory.
  ///
  /// In en, this message translates to:
  /// **'Live location'**
  String get friendLiveLocationCategory;

  /// No description provided for @friendMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent to {name}'**
  String friendMessageSent(String name);

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @friendMessageFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get friendMessageFieldHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @manageFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage friends'**
  String get manageFriendsTitle;

  /// No description provided for @shareLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Share live location'**
  String get shareLiveLocation;

  /// No description provided for @friendsSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'See where your friends are'**
  String get friendsSignedOutTitle;

  /// No description provided for @friendsSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Nostr to follow your friends and share your live location with them.'**
  String get friendsSignedOutBody;

  /// No description provided for @couldNotLoadYourFriends.
  ///
  /// In en, this message translates to:
  /// **'Could not load your friends'**
  String get couldNotLoadYourFriends;

  /// No description provided for @friendsSectionLiveNow.
  ///
  /// In en, this message translates to:
  /// **'LIVE NOW'**
  String get friendsSectionLiveNow;

  /// No description provided for @friendsSectionAll.
  ///
  /// In en, this message translates to:
  /// **'ALL FRIENDS'**
  String get friendsSectionAll;

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends yet'**
  String get noFriendsYet;

  /// No description provided for @friendsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add people to your \"friends\" list to share your live location with them.'**
  String get friendsEmptyBody;

  /// No description provided for @addFriends.
  ///
  /// In en, this message translates to:
  /// **'Add friends'**
  String get addFriends;

  /// No description provided for @friendLabel.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get friendLabel;

  /// No description provided for @friendsLiveDistance.
  ///
  /// In en, this message translates to:
  /// **'Live · {distance} away'**
  String friendsLiveDistance(String distance);

  /// No description provided for @friendsNotSharingName.
  ///
  /// In en, this message translates to:
  /// **'{name} is not sharing right now'**
  String friendsNotSharingName(String name);

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @manageFriendsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Nostr to manage your friends.'**
  String get manageFriendsSignIn;

  /// No description provided for @manageFriendsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add people from the people you follow, or scan their npub QR code. Only these people can see your live location.'**
  String get manageFriendsEmptyBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @manageFriendsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String manageFriendsRemoved(String name);

  /// No description provided for @manageFriendsRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String manageFriendsRemoveConfirm(String name);

  /// No description provided for @manageFriendsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'They will no longer be able to see your live location.'**
  String get manageFriendsRemoveBody;

  /// No description provided for @couldNotLoadFollowing.
  ///
  /// In en, this message translates to:
  /// **'Could not load who you follow'**
  String get couldNotLoadFollowing;

  /// No description provided for @followingFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter people you follow'**
  String get followingFilterHint;

  /// No description provided for @followingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You do not follow anyone yet'**
  String get followingEmptyTitle;

  /// No description provided for @followingNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get followingNoMatches;

  /// No description provided for @followingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Follow people on Nostr first, then add them here.'**
  String get followingEmptyBody;

  /// No description provided for @followingNoMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or key.'**
  String get followingNoMatchesBody;

  /// No description provided for @followingAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get followingAdded;

  /// No description provided for @followingAddedName.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String followingAddedName(String name);

  /// No description provided for @manageFriendsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this list. It is stored encrypted in your own Nostr set, so relays never learn who your friends are.'**
  String get manageFriendsPrivacyNote;

  /// No description provided for @profileRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, bio and picture'**
  String get profileRowSubtitle;

  /// No description provided for @profileRelaysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where your notes and messages are carried'**
  String get profileRelaysSubtitle;

  /// No description provided for @profileFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See who is sharing and share your location'**
  String get profileFriendsSubtitle;

  /// No description provided for @profilePublicNotice.
  ///
  /// In en, this message translates to:
  /// **'Your profile and relay lists are public. Your live location is end-to-end encrypted to the friends you pick — relays never see your coordinates, your name or who you are.'**
  String get profilePublicNotice;

  /// No description provided for @shareLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Let friends find you'**
  String get shareLiveTitle;

  /// No description provided for @shareLiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You choose who sees it and for how long.'**
  String get shareLiveSubtitle;

  /// No description provided for @shareLiveWithLabel.
  ///
  /// In en, this message translates to:
  /// **'SHARE WITH'**
  String get shareLiveWithLabel;

  /// No description provided for @shareLiveDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'FOR HOW LONG?'**
  String get shareLiveDurationLabel;

  /// No description provided for @shareLiveStopAt.
  ///
  /// In en, this message translates to:
  /// **'Sharing will stop automatically at {time}.'**
  String shareLiveStopAt(String time);

  /// No description provided for @shareLiveStop.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get shareLiveStop;

  /// No description provided for @shareLiveNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'None selected'**
  String get shareLiveNoneSelected;

  /// No description provided for @shareLiveSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String shareLiveSelectedCount(int count);

  /// No description provided for @shareLiveSelectFriends.
  ///
  /// In en, this message translates to:
  /// **'Select friends to share with'**
  String get shareLiveSelectFriends;

  /// No description provided for @shareLiveWithFriends.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share live with 1 friend} other{Share live with {count} friends}}'**
  String shareLiveWithFriends(int count);

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnection;

  /// No description provided for @shareLiveNoFriendsBody.
  ///
  /// In en, this message translates to:
  /// **'Add people to your friends list to share your location with them.'**
  String get shareLiveNoFriendsBody;

  /// No description provided for @shareLiveSharingWithYou.
  ///
  /// In en, this message translates to:
  /// **'Sharing live with you'**
  String get shareLiveSharingWithYou;

  /// No description provided for @shareLiveNobodyYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get shareLiveNobodyYet;

  /// No description provided for @shareLiveOnlyName.
  ///
  /// In en, this message translates to:
  /// **'Only {name}'**
  String shareLiveOnlyName(String name);

  /// No description provided for @shareLiveNameAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String shareLiveNameAnd(String first, String second);

  /// No description provided for @shareLiveOnlyMore.
  ///
  /// In en, this message translates to:
  /// **'Only {names} and {count} more'**
  String shareLiveOnlyMore(String names, int count);

  /// No description provided for @shareLiveWhoCanSee.
  ///
  /// In en, this message translates to:
  /// **'{who} can see your location'**
  String shareLiveWhoCanSee(String who);

  /// No description provided for @shareLivePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'The share is end-to-end encrypted to each friend, and your friends list is private. Anyone you do not select cannot see it.'**
  String get shareLivePrivacyNote;

  /// No description provided for @shareLiveSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share your location'**
  String get shareLiveSignInTitle;

  /// No description provided for @shareLiveSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Live location is shared with friends over Nostr, encrypted to each of them.'**
  String get shareLiveSignInBody;

  /// No description provided for @shareLiveStarted.
  ///
  /// In en, this message translates to:
  /// **'You are sharing your live location'**
  String get shareLiveStarted;

  /// No description provided for @pushLiveShareSharing.
  ///
  /// In en, this message translates to:
  /// **'is sharing their location with you'**
  String get pushLiveShareSharing;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInFailedDefault.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Try again.'**
  String get signInFailedDefault;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Nostr'**
  String get signInTitle;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'A Nostr identity lets you share your live location with friends, encrypted to each of them.'**
  String get signInBody;

  /// No description provided for @signInSignerAppLabel.
  ///
  /// In en, this message translates to:
  /// **'SIGNER APP'**
  String get signInSignerAppLabel;

  /// No description provided for @signInWithSignerApp.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a signer app'**
  String get signInWithSignerApp;

  /// No description provided for @signInSignerAppHint.
  ///
  /// In en, this message translates to:
  /// **'Approves a sign-in request in an installed Nostr signer app (for example Amber) — your key never enters Maps.'**
  String get signInSignerAppHint;

  /// No description provided for @signInBunkerLabel.
  ///
  /// In en, this message translates to:
  /// **'BUNKER'**
  String get signInBunkerLabel;

  /// No description provided for @signInWithBunker.
  ///
  /// In en, this message translates to:
  /// **'Connect with a bunker'**
  String get signInWithBunker;

  /// No description provided for @signInPrivateKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'PRIVATE KEY'**
  String get signInPrivateKeyLabel;

  /// No description provided for @signInPrivateKeyHint.
  ///
  /// In en, this message translates to:
  /// **'nsec… or 64-character hex key'**
  String get signInPrivateKeyHint;

  /// No description provided for @signInWithPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a private key'**
  String get signInWithPrivateKey;

  /// No description provided for @signInPrivateKeyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your private key never leaves this device. Only paste it into apps you trust.'**
  String get signInPrivateKeyNotice;

  /// No description provided for @signInNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New to Nostr?'**
  String get signInNewTitle;

  /// No description provided for @signInNewBody.
  ///
  /// In en, this message translates to:
  /// **'Create a new identity — we generate the keys and walk you through your profile and relays.'**
  String get signInNewBody;

  /// No description provided for @signInCreateIdentity.
  ///
  /// In en, this message translates to:
  /// **'Create a new identity'**
  String get signInCreateIdentity;

  /// No description provided for @signInApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve the connection'**
  String get signInApproveTitle;

  /// No description provided for @signInOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get signInOpenLink;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your identity'**
  String get signUpTitle;

  /// No description provided for @signUpStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 3'**
  String signUpStep(int step);

  /// No description provided for @signUpCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create an identity. Try again.'**
  String get signUpCreateFailed;

  /// No description provided for @signUpIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new Nostr identity'**
  String get signUpIdentityTitle;

  /// No description provided for @signUpIdentityBody.
  ///
  /// In en, this message translates to:
  /// **'We generate a key pair on this device. Your public key lets people find you; your private key (nsec) is how you sign in — nobody else should ever see it.'**
  String get signUpIdentityBody;

  /// No description provided for @signUpCreateMyIdentity.
  ///
  /// In en, this message translates to:
  /// **'Create my identity'**
  String get signUpCreateMyIdentity;

  /// No description provided for @signUpSaveKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your private key'**
  String get signUpSaveKeyTitle;

  /// No description provided for @signUpSaveKeyBody.
  ///
  /// In en, this message translates to:
  /// **'This is the only time we show it. Store it somewhere safe — with it anyone can control your identity, and without it you cannot sign back in.'**
  String get signUpSaveKeyBody;

  /// No description provided for @signUpSavedKeyContinue.
  ///
  /// In en, this message translates to:
  /// **'I saved my key — continue'**
  String get signUpSavedKeyContinue;

  /// No description provided for @signUpProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get signUpProfileTitle;

  /// No description provided for @signUpProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Add a name, a short bio and a picture so friends recognise you. You can change all of this later.'**
  String get signUpProfileBody;

  /// No description provided for @signUpSaveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get signUpSaveAndContinue;

  /// No description provided for @signUpSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get signUpSkip;

  /// No description provided for @signUpRelaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Your relays'**
  String get signUpRelaysTitle;

  /// No description provided for @signUpRelaysBody.
  ///
  /// In en, this message translates to:
  /// **'Relays are the servers that carry your notes and messages. We have filled in a good default for both lists; change them any time.'**
  String get signUpRelaysBody;

  /// No description provided for @signUpFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get signUpFinish;

  /// No description provided for @signUpSetUpLater.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get signUpSetUpLater;

  /// No description provided for @signUpDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You are all set'**
  String get signUpDoneTitle;

  /// No description provided for @signUpDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your identity is ready. Find friends, share your live location and explore the map.'**
  String get signUpDoneBody;

  /// No description provided for @signUpGoToProfile.
  ///
  /// In en, this message translates to:
  /// **'Go to my profile'**
  String get signUpGoToProfile;

  /// No description provided for @signUpPrivateKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Private key (nsec)'**
  String get signUpPrivateKeyTitle;

  /// No description provided for @signUpHidePrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Hide private key'**
  String get signUpHidePrivateKey;

  /// No description provided for @signUpShowPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Show private key'**
  String get signUpShowPrivateKey;

  /// No description provided for @signUpCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get signUpCopyKey;

  /// No description provided for @signUpPrivateKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Private key copied'**
  String get signUpPrivateKeyCopied;

  /// No description provided for @friendsLiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend live} other{{count} friends live}}'**
  String friendsLiveCount(int count);

  /// No description provided for @friendsNoOneSharing.
  ///
  /// In en, this message translates to:
  /// **'No friend is sharing right now'**
  String get friendsNoOneSharing;

  /// No description provided for @liveShareFriendCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String liveShareFriendCount(int count);

  /// No description provided for @liveShareVisibleTo.
  ///
  /// In en, this message translates to:
  /// **'Visible to {friends} until {time} ({left} left)'**
  String liveShareVisibleTo(String friends, String time, String left);

  /// No description provided for @liveShareChooseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose who sees it and for how long.'**
  String get liveShareChooseSubtitle;

  /// No description provided for @liveShareActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing your live location'**
  String get liveShareActiveTitle;

  /// No description provided for @liveShareOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Your live location is off'**
  String get liveShareOffTitle;

  /// No description provided for @liveShareStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get liveShareStop;

  /// No description provided for @liveShareShareLive.
  ///
  /// In en, this message translates to:
  /// **'Share live'**
  String get liveShareShareLive;

  /// No description provided for @couldNotReadImage.
  ///
  /// In en, this message translates to:
  /// **'Could not read that image'**
  String get couldNotReadImage;

  /// No description provided for @imageFormatNotSupported.
  ///
  /// In en, this message translates to:
  /// **'That image format is not supported'**
  String get imageFormatNotSupported;

  /// No description provided for @couldNotOpenPhotoPicker.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo picker'**
  String get couldNotOpenPhotoPicker;

  /// No description provided for @avatarDragToMove.
  ///
  /// In en, this message translates to:
  /// **'Drag to move, slide to zoom'**
  String get avatarDragToMove;

  /// No description provided for @avatarTapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap a picture to change it'**
  String get avatarTapToChange;

  /// No description provided for @avatarAddPicture.
  ///
  /// In en, this message translates to:
  /// **'Add a profile picture'**
  String get avatarAddPicture;

  /// No description provided for @avatarOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get avatarOpening;

  /// No description provided for @avatarChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get avatarChangePhoto;

  /// No description provided for @avatarChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get avatarChoosePhoto;

  /// No description provided for @couldNotReadImageRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not read that image. Try another one.'**
  String get couldNotReadImageRetry;

  /// No description provided for @couldNotSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Try again.'**
  String get couldNotSaveProfile;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileNameHint;

  /// No description provided for @profileBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileBioLabel;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'A few words about you'**
  String get profileBioHint;

  /// No description provided for @profileFormPublicNotice.
  ///
  /// In en, this message translates to:
  /// **'Your name, bio and picture are public. Anyone can see them, and other apps may copy them — so do not put anything private here.'**
  String get profileFormPublicNotice;

  /// No description provided for @qrNoCode.
  ///
  /// In en, this message translates to:
  /// **'No code to show yet'**
  String get qrNoCode;

  /// No description provided for @relaysKeepOne.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one relay.'**
  String get relaysKeepOne;

  /// No description provided for @couldNotSaveRelays.
  ///
  /// In en, this message translates to:
  /// **'Could not save your relays. Try again.'**
  String get couldNotSaveRelays;

  /// No description provided for @relaysNip65Title.
  ///
  /// In en, this message translates to:
  /// **'NIP-65 relays'**
  String get relaysNip65Title;

  /// No description provided for @relaysNip65Body.
  ///
  /// In en, this message translates to:
  /// **'Where you publish and read notes. Mark each one as your inbox (reading), your outbox (publishing) or both.'**
  String get relaysNip65Body;

  /// No description provided for @relayMarkerBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get relayMarkerBoth;

  /// No description provided for @relayMarkerInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get relayMarkerInbox;

  /// No description provided for @relayMarkerOutbox.
  ///
  /// In en, this message translates to:
  /// **'Outbox'**
  String get relayMarkerOutbox;

  /// No description provided for @relaysDmTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct message relays'**
  String get relaysDmTitle;

  /// No description provided for @relaysDmBody.
  ///
  /// In en, this message translates to:
  /// **'Where friends send you encrypted (NIP-17) messages and live locations.'**
  String get relaysDmBody;

  /// No description provided for @relaysPublicNotice.
  ///
  /// In en, this message translates to:
  /// **'Your relay lists are public. Anyone can see which relays you use — that is normal and how the network finds you.'**
  String get relaysPublicNotice;

  /// No description provided for @relayErrorEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter a relay URL.'**
  String get relayErrorEnter;

  /// No description provided for @relayErrorScheme.
  ///
  /// In en, this message translates to:
  /// **'A relay URL starts with wss:// or ws://'**
  String get relayErrorScheme;

  /// No description provided for @relayErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'That does not look like a valid relay URL.'**
  String get relayErrorInvalid;

  /// No description provided for @removeRelay.
  ///
  /// In en, this message translates to:
  /// **'Remove relay'**
  String get removeRelay;

  /// No description provided for @couldNotLoadReviews.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews'**
  String get couldNotLoadReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @beFirstToReview.
  ///
  /// In en, this message translates to:
  /// **'Be the first to review'**
  String get beFirstToReview;

  /// No description provided for @noFriendReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews from friends yet'**
  String get noFriendReviewsYet;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @reviewAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Review average {stars} · {count}'**
  String reviewAverageLabel(String stars, String count);

  /// No description provided for @friendReviewsShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing your friends’ reviews'**
  String get friendReviewsShowing;

  /// No description provided for @friendReviewsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended by your friends'**
  String get friendReviewsRecommended;

  /// No description provided for @friendsReviewedPlace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend has reviewed this place} other{{count} friends have reviewed this place}}'**
  String friendsReviewedPlace(int count);

  /// No description provided for @helpful.
  ///
  /// In en, this message translates to:
  /// **'Helpful'**
  String get helpful;

  /// No description provided for @shareReview.
  ///
  /// In en, this message translates to:
  /// **'Share review'**
  String get shareReview;

  /// No description provided for @reviewOptions.
  ///
  /// In en, this message translates to:
  /// **'Review options'**
  String get reviewOptions;

  /// No description provided for @reviewReported.
  ///
  /// In en, this message translates to:
  /// **'Thanks — this review was reported'**
  String get reviewReported;

  /// No description provided for @editReview.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get editReview;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reviewedByShort.
  ///
  /// In en, this message translates to:
  /// **'{name} reviewed this place'**
  String reviewedByShort(String name);

  /// No description provided for @reviewCopied.
  ///
  /// In en, this message translates to:
  /// **'Review copied'**
  String get reviewCopied;

  /// No description provided for @reviewPublished.
  ///
  /// In en, this message translates to:
  /// **'Review published'**
  String get reviewPublished;

  /// No description provided for @reviewEditAnytime.
  ///
  /// In en, this message translates to:
  /// **'You can edit your review anytime.'**
  String get reviewEditAnytime;

  /// No description provided for @reviewHowWasVisit.
  ///
  /// In en, this message translates to:
  /// **'How was your visit?'**
  String get reviewHowWasVisit;

  /// No description provided for @reviewOutOfFive.
  ///
  /// In en, this message translates to:
  /// **'{stars} out of 5'**
  String reviewOutOfFive(int stars);

  /// No description provided for @reviewPricePerPerson.
  ///
  /// In en, this message translates to:
  /// **'Price per person'**
  String get reviewPricePerPerson;

  /// No description provided for @reviewYourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get reviewYourReview;

  /// No description provided for @reviewPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Share details of your own experience at this place'**
  String get reviewPlaceholder;

  /// No description provided for @reviewAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get reviewAddPhotos;

  /// No description provided for @reviewRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get reviewRemovePhoto;

  /// No description provided for @reviewVisibilityFriends.
  ///
  /// In en, this message translates to:
  /// **'Share with friends'**
  String get reviewVisibilityFriends;

  /// No description provided for @reviewVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public review'**
  String get reviewVisibilityPublic;

  /// No description provided for @reviewVisibilityFriendsBody.
  ///
  /// In en, this message translates to:
  /// **'Only your friends can see this review.'**
  String get reviewVisibilityFriendsBody;

  /// No description provided for @reviewVisibilityPublicBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone can see this review.'**
  String get reviewVisibilityPublicBody;

  /// No description provided for @reviewChoosePrice.
  ///
  /// In en, this message translates to:
  /// **'Choose a price range to publish.'**
  String get reviewChoosePrice;

  /// No description provided for @reviewFriendsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Friends-only reviews are not available yet.'**
  String get reviewFriendsUnavailable;

  /// No description provided for @reviewPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish review'**
  String get reviewPublish;

  /// No description provided for @couldNotReadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not read that photo'**
  String get couldNotReadPhoto;

  /// No description provided for @reviewRatingPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get reviewRatingPoor;

  /// No description provided for @reviewRatingFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get reviewRatingFair;

  /// No description provided for @reviewRatingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewRatingGood;

  /// No description provided for @reviewRatingGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get reviewRatingGreat;

  /// No description provided for @reviewRatingExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get reviewRatingExcellent;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your feedback was sent.'**
  String get feedbackThanks;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSend;

  /// No description provided for @feedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Your report goes straight to the OpenMaps team end-to-end encrypted. Please describe your issue and add a user story.\n\n'**
  String get feedbackIntro;

  /// No description provided for @feedbackExamplePrefix.
  ///
  /// In en, this message translates to:
  /// **'Example user story: '**
  String get feedbackExamplePrefix;

  /// No description provided for @feedbackExampleAsA.
  ///
  /// In en, this message translates to:
  /// **'“As a '**
  String get feedbackExampleAsA;

  /// No description provided for @feedbackExampleUser.
  ///
  /// In en, this message translates to:
  /// **'user'**
  String get feedbackExampleUser;

  /// No description provided for @feedbackExampleWant.
  ///
  /// In en, this message translates to:
  /// **', I want to be able to '**
  String get feedbackExampleWant;

  /// No description provided for @feedbackExampleSeeLocation.
  ///
  /// In en, this message translates to:
  /// **'see my location on the map'**
  String get feedbackExampleSeeLocation;

  /// No description provided for @feedbackExampleSoThat.
  ///
  /// In en, this message translates to:
  /// **' so that I can '**
  String get feedbackExampleSoThat;

  /// No description provided for @feedbackExampleNavigate.
  ///
  /// In en, this message translates to:
  /// **'navigate easily'**
  String get feedbackExampleNavigate;

  /// No description provided for @feedbackExampleEnd.
  ///
  /// In en, this message translates to:
  /// **'.”'**
  String get feedbackExampleEnd;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'What happened?\nWhat did you expect?\nUser Story'**
  String get feedbackHint;

  /// No description provided for @feedbackNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Feedback isn\'t set up in this build — no recipient key was configured.'**
  String get feedbackNotConfigured;

  /// No description provided for @feedbackAnonymous.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in, so this report is sent from an anonymous identity.'**
  String get feedbackAnonymous;

  /// No description provided for @feedbackSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// No description provided for @feedbackScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get feedbackScreenshot;

  /// No description provided for @sendAlphaFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send alpha feedback'**
  String get sendAlphaFeedback;

  /// No description provided for @tripDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get tripDetailTitle;

  /// No description provided for @tripDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tripDuration;

  /// No description provided for @tripRecordedPoints.
  ///
  /// In en, this message translates to:
  /// **'Recorded points'**
  String get tripRecordedPoints;

  /// No description provided for @tripExportGpx.
  ///
  /// In en, this message translates to:
  /// **'Export GPX'**
  String get tripExportGpx;

  /// No description provided for @tripDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete trip'**
  String get tripDelete;

  /// No description provided for @tripGpxExported.
  ///
  /// In en, this message translates to:
  /// **'GPX exported to {path}'**
  String tripGpxExported(String path);

  /// No description provided for @tripGpxClipboardFallback.
  ///
  /// In en, this message translates to:
  /// **'Saved to the clipboard (file export unavailable)'**
  String get tripGpxClipboardFallback;

  /// No description provided for @tripGpxCopied.
  ///
  /// In en, this message translates to:
  /// **'GPX copied to the clipboard'**
  String get tripGpxCopied;

  /// No description provided for @tripMissing.
  ///
  /// In en, this message translates to:
  /// **'This trip is no longer available'**
  String get tripMissing;

  /// No description provided for @tripsEmptyRecordingOff.
  ///
  /// In en, this message translates to:
  /// **'No trips recorded yet. Turn recording on to save the routes you navigate.'**
  String get tripsEmptyRecordingOff;

  /// No description provided for @tripsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips yet. Start navigation and your route is recorded here.'**
  String get tripsEmpty;

  /// No description provided for @tripsRecordingOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip recording is off'**
  String get tripsRecordingOffTitle;

  /// No description provided for @tripsRecordingOffBody.
  ///
  /// In en, this message translates to:
  /// **'New trips are not saved. Turn recording back on to keep the routes you navigate.'**
  String get tripsRecordingOffBody;

  /// No description provided for @tripsRecordingEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on trip recording'**
  String get tripsRecordingEnable;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateReadyBody.
  ///
  /// In en, this message translates to:
  /// **'OpenMaps {version} is ready to install'**
  String updateReadyBody(String version);

  /// No description provided for @updateRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get updateRequired;

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update…'**
  String get updateDownloading;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updateInstalling;

  /// No description provided for @resetToDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get resetToDefaults;

  /// No description provided for @cycleOptionBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get cycleOptionBike;

  /// No description provided for @cycleOptionType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get cycleOptionType;

  /// No description provided for @cycleOptionHills.
  ///
  /// In en, this message translates to:
  /// **'Hills'**
  String get cycleOptionHills;

  /// No description provided for @weightAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get weightAvoid;

  /// No description provided for @weightPrefer.
  ///
  /// In en, this message translates to:
  /// **'Prefer'**
  String get weightPrefer;

  /// No description provided for @cycleOptionAvoidBadSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Avoid bad surfaces'**
  String get cycleOptionAvoidBadSurfaces;

  /// No description provided for @cycleOptionRoads.
  ///
  /// In en, this message translates to:
  /// **'Roads'**
  String get cycleOptionRoads;

  /// No description provided for @weightPaths.
  ///
  /// In en, this message translates to:
  /// **'Paths'**
  String get weightPaths;

  /// No description provided for @cycleOptionSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get cycleOptionSpeed;

  /// No description provided for @cycleOptionAvoidEdges.
  ///
  /// In en, this message translates to:
  /// **'Avoid edges'**
  String get cycleOptionAvoidEdges;

  /// No description provided for @cycleOptionAvoidEdgesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip dead-end roads'**
  String get cycleOptionAvoidEdgesSubtitle;

  /// No description provided for @walkOptionWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get walkOptionWalking;

  /// No description provided for @walkOptionSpeed.
  ///
  /// In en, this message translates to:
  /// **'Walking Speed'**
  String get walkOptionSpeed;

  /// No description provided for @walkOptionLit.
  ///
  /// In en, this message translates to:
  /// **'Use Lit Streets'**
  String get walkOptionLit;

  /// No description provided for @walkOptionHills.
  ///
  /// In en, this message translates to:
  /// **'Use Hills'**
  String get walkOptionHills;

  /// No description provided for @walkOptionMaxHiking.
  ///
  /// In en, this message translates to:
  /// **'Maximum Hiking Difficulty'**
  String get walkOptionMaxHiking;

  /// No description provided for @walkOptionPedestrianType.
  ///
  /// In en, this message translates to:
  /// **'Pedestrian Type'**
  String get walkOptionPedestrianType;

  /// No description provided for @walkTooltipSpeed.
  ///
  /// In en, this message translates to:
  /// **'Sets the ETA, not the route. Default 5.1 km/h; wheelchair 4.0.'**
  String get walkTooltipSpeed;

  /// No description provided for @walkTooltipLit.
  ///
  /// In en, this message translates to:
  /// **'After-dark preference. 0 ignores lighting; 1 avoids unlit streets.'**
  String get walkTooltipLit;

  /// No description provided for @walkTooltipHills.
  ///
  /// In en, this message translates to:
  /// **'Climb preference. 0 avoids hills; 1 takes the shorter hilly path.'**
  String get walkTooltipHills;

  /// No description provided for @walkTooltipHiking.
  ///
  /// In en, this message translates to:
  /// **'Roughest OSM trail grade allowed (sac_scale 0–6); 5 = demanding hiking.'**
  String get walkTooltipHiking;

  /// No description provided for @walkTooltipType.
  ///
  /// In en, this message translates to:
  /// **'Routing profile: Foot, Wheelchair (step-free, slower) or Blind (extra crossing cues).'**
  String get walkTooltipType;

  /// No description provided for @walkWillingness.
  ///
  /// In en, this message translates to:
  /// **'{value} willingness'**
  String walkWillingness(String value);

  /// No description provided for @walkDifficulty.
  ///
  /// In en, this message translates to:
  /// **'{value} difficulty'**
  String walkDifficulty(String value);

  /// No description provided for @minutesEarly.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min early'**
  String minutesEarly(int minutes);

  /// No description provided for @minutesLate.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min late'**
  String minutesLate(int minutes);

  /// No description provided for @transitCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get transitCancelled;

  /// No description provided for @transitOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get transitOnTime;

  /// No description provided for @transitScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get transitScheduled;

  /// No description provided for @transitNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get transitNow;

  /// No description provided for @transitMinAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String transitMinAgo(int minutes);

  /// No description provided for @transitInMin.
  ///
  /// In en, this message translates to:
  /// **'in {minutes} min'**
  String transitInMin(int minutes);

  /// No description provided for @transitLeaveNow.
  ///
  /// In en, this message translates to:
  /// **'Leave now'**
  String get transitLeaveNow;

  /// No description provided for @transitDepartAt.
  ///
  /// In en, this message translates to:
  /// **'Depart at'**
  String get transitDepartAt;

  /// No description provided for @transitArriveBy.
  ///
  /// In en, this message translates to:
  /// **'Arrive by'**
  String get transitArriveBy;

  /// No description provided for @transitChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get transitChooseTime;

  /// No description provided for @transitPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get transitPreviousMonth;

  /// No description provided for @transitNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get transitNextMonth;

  /// No description provided for @transitSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get transitSet;

  /// No description provided for @transitTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get transitTime;

  /// No description provided for @transitEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get transitEarlier;

  /// No description provided for @transitLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get transitLater;

  /// No description provided for @transitPrefer.
  ///
  /// In en, this message translates to:
  /// **'Prefer'**
  String get transitPrefer;

  /// No description provided for @transitRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get transitRoute;

  /// No description provided for @transitFewerTransfers.
  ///
  /// In en, this message translates to:
  /// **'Fewer transfers'**
  String get transitFewerTransfers;

  /// No description provided for @transitLessWalking.
  ///
  /// In en, this message translates to:
  /// **'Less walking'**
  String get transitLessWalking;

  /// No description provided for @transitBikeToStop.
  ///
  /// In en, this message translates to:
  /// **'Bike to stop'**
  String get transitBikeToStop;

  /// No description provided for @transitBikeFromStop.
  ///
  /// In en, this message translates to:
  /// **'Bike from stop'**
  String get transitBikeFromStop;

  /// No description provided for @transitMaxBikeToStop.
  ///
  /// In en, this message translates to:
  /// **'Max bike time to stop'**
  String get transitMaxBikeToStop;

  /// No description provided for @transitMaxBikeFromStop.
  ///
  /// In en, this message translates to:
  /// **'Max bike time from stop'**
  String get transitMaxBikeFromStop;

  /// No description provided for @transitMaxBikeBody.
  ///
  /// In en, this message translates to:
  /// **'The longest you will bike to or from a transit stop. Longer lets the planner pick a farther stop.'**
  String get transitMaxBikeBody;

  /// No description provided for @transitUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to'**
  String get transitUpTo;

  /// No description provided for @transitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String transitMinutes(int minutes);

  /// No description provided for @transitLessTime.
  ///
  /// In en, this message translates to:
  /// **'Less time'**
  String get transitLessTime;

  /// No description provided for @transitMoreTime.
  ///
  /// In en, this message translates to:
  /// **'More time'**
  String get transitMoreTime;

  /// No description provided for @couldNotFindJourney.
  ///
  /// In en, this message translates to:
  /// **'Could not find a journey'**
  String get couldNotFindJourney;

  /// No description provided for @noJourneysFound.
  ///
  /// In en, this message translates to:
  /// **'No journeys found for this time.'**
  String get noJourneysFound;

  /// No description provided for @transitDeparturesFrom.
  ///
  /// In en, this message translates to:
  /// **'From {stop}'**
  String transitDeparturesFrom(String stop);

  /// No description provided for @couldNotLoadDepartures.
  ///
  /// In en, this message translates to:
  /// **'Could not load departures'**
  String get couldNotLoadDepartures;

  /// No description provided for @noMoreDepartures.
  ///
  /// In en, this message translates to:
  /// **'No more departures today'**
  String get noMoreDepartures;

  /// No description provided for @transitDeparting.
  ///
  /// In en, this message translates to:
  /// **'Departing'**
  String get transitDeparting;

  /// No description provided for @transitDeparts.
  ///
  /// In en, this message translates to:
  /// **'Departs {time}'**
  String transitDeparts(String time);

  /// No description provided for @transitWait.
  ///
  /// In en, this message translates to:
  /// **'Wait {duration}'**
  String transitWait(String duration);

  /// No description provided for @transitToHeadsign.
  ///
  /// In en, this message translates to:
  /// **'to {headsign}'**
  String transitToHeadsign(String headsign);

  /// No description provided for @transitStopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String transitStopsCount(int count);

  /// No description provided for @transitCurrentPosition.
  ///
  /// In en, this message translates to:
  /// **'Current position'**
  String get transitCurrentPosition;

  /// No description provided for @platformTrack.
  ///
  /// In en, this message translates to:
  /// **'Platform {track}'**
  String platformTrack(String track);

  /// No description provided for @transitToDestination.
  ///
  /// In en, this message translates to:
  /// **'to {destination}'**
  String transitToDestination(String destination);

  /// No description provided for @noDeparturesForStop.
  ///
  /// In en, this message translates to:
  /// **'No departures found for this stop'**
  String get noDeparturesForStop;

  /// No description provided for @earlierDepartures.
  ///
  /// In en, this message translates to:
  /// **'Earlier departures'**
  String get earlierDepartures;

  /// No description provided for @laterDepartures.
  ///
  /// In en, this message translates to:
  /// **'Later departures'**
  String get laterDepartures;

  /// No description provided for @backToDepartures.
  ///
  /// In en, this message translates to:
  /// **'Back to departures'**
  String get backToDepartures;

  /// No description provided for @couldNotLoadTrain.
  ///
  /// In en, this message translates to:
  /// **'Could not load the train'**
  String get couldNotLoadTrain;

  /// No description provided for @transitMonthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get transitMonthJanuary;

  /// No description provided for @transitMonthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get transitMonthFebruary;

  /// No description provided for @transitMonthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get transitMonthMarch;

  /// No description provided for @transitMonthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get transitMonthApril;

  /// No description provided for @transitMonthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get transitMonthMay;

  /// No description provided for @transitMonthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get transitMonthJune;

  /// No description provided for @transitMonthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get transitMonthJuly;

  /// No description provided for @transitMonthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get transitMonthAugust;

  /// No description provided for @transitMonthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get transitMonthSeptember;

  /// No description provided for @transitMonthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get transitMonthOctober;

  /// No description provided for @transitMonthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get transitMonthNovember;

  /// No description provided for @transitMonthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get transitMonthDecember;

  /// No description provided for @transitWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get transitWeekdayMon;

  /// No description provided for @transitWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get transitWeekdayTue;

  /// No description provided for @transitWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get transitWeekdayWed;

  /// No description provided for @transitWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get transitWeekdayThu;

  /// No description provided for @transitWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get transitWeekdayFri;

  /// No description provided for @transitWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get transitWeekdaySat;

  /// No description provided for @transitWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get transitWeekdaySun;

  /// No description provided for @placeOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get placeOpeningHours;

  /// No description provided for @placeEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get placeEveryDay;

  /// No description provided for @placeOpen24Hours.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get placeOpen24Hours;

  /// No description provided for @photosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get photosEmpty;

  /// No description provided for @photoFromOsm.
  ///
  /// In en, this message translates to:
  /// **'Photo from OpenStreetMap'**
  String get photoFromOsm;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get photoUnavailable;

  /// No description provided for @osmTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap tags ({count})'**
  String osmTagsTitle(int count);

  /// No description provided for @paymentSection.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentSection;

  /// No description provided for @paymentNotListed.
  ///
  /// In en, this message translates to:
  /// **'Payment options not listed'**
  String get paymentNotListed;

  /// No description provided for @paymentNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not accepted: {methods}'**
  String paymentNotAccepted(String methods);

  /// No description provided for @paymentCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get paymentCards;

  /// No description provided for @paymentCreditCards.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get paymentCreditCards;

  /// No description provided for @paymentDebitCards.
  ///
  /// In en, this message translates to:
  /// **'Debit cards'**
  String get paymentDebitCards;

  /// No description provided for @paymentOnly.
  ///
  /// In en, this message translates to:
  /// **'{name} (only)'**
  String paymentOnly(String name);

  /// No description provided for @catBar.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get catBar;

  /// No description provided for @catBiergarten.
  ///
  /// In en, this message translates to:
  /// **'Biergarten'**
  String get catBiergarten;

  /// No description provided for @catCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafes'**
  String get catCafe;

  /// No description provided for @catFastFood.
  ///
  /// In en, this message translates to:
  /// **'Fast food'**
  String get catFastFood;

  /// No description provided for @catFoodCourt.
  ///
  /// In en, this message translates to:
  /// **'Food court'**
  String get catFoodCourt;

  /// No description provided for @catIceCream.
  ///
  /// In en, this message translates to:
  /// **'Ice cream'**
  String get catIceCream;

  /// No description provided for @catPub.
  ///
  /// In en, this message translates to:
  /// **'Pubs'**
  String get catPub;

  /// No description provided for @catRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get catRestaurant;

  /// No description provided for @catBicycleParking.
  ///
  /// In en, this message translates to:
  /// **'Bicycle parking'**
  String get catBicycleParking;

  /// No description provided for @catBicycleRepairStation.
  ///
  /// In en, this message translates to:
  /// **'Bicycle repair station'**
  String get catBicycleRepairStation;

  /// No description provided for @catBicycleRental.
  ///
  /// In en, this message translates to:
  /// **'Bicycle rental'**
  String get catBicycleRental;

  /// No description provided for @catBicycleWash.
  ///
  /// In en, this message translates to:
  /// **'Bicycle wash'**
  String get catBicycleWash;

  /// No description provided for @catBoatRental.
  ///
  /// In en, this message translates to:
  /// **'Boat rental'**
  String get catBoatRental;

  /// No description provided for @catBoatSharing.
  ///
  /// In en, this message translates to:
  /// **'Boat sharing'**
  String get catBoatSharing;

  /// No description provided for @catBoatStorage.
  ///
  /// In en, this message translates to:
  /// **'Boat storage'**
  String get catBoatStorage;

  /// No description provided for @catBusStation.
  ///
  /// In en, this message translates to:
  /// **'Bus station'**
  String get catBusStation;

  /// No description provided for @catCarRental.
  ///
  /// In en, this message translates to:
  /// **'Car rental'**
  String get catCarRental;

  /// No description provided for @catCarSharing.
  ///
  /// In en, this message translates to:
  /// **'Car sharing'**
  String get catCarSharing;

  /// No description provided for @catCarWash.
  ///
  /// In en, this message translates to:
  /// **'Car wash'**
  String get catCarWash;

  /// No description provided for @catChargingStation.
  ///
  /// In en, this message translates to:
  /// **'Charging station'**
  String get catChargingStation;

  /// No description provided for @catCompressedAir.
  ///
  /// In en, this message translates to:
  /// **'Compressed air'**
  String get catCompressedAir;

  /// No description provided for @catDriverTraining.
  ///
  /// In en, this message translates to:
  /// **'Driver training'**
  String get catDriverTraining;

  /// No description provided for @catFerryTerminal.
  ///
  /// In en, this message translates to:
  /// **'Ferry terminal'**
  String get catFerryTerminal;

  /// No description provided for @catFuel.
  ///
  /// In en, this message translates to:
  /// **'Gas stations'**
  String get catFuel;

  /// No description provided for @catGritBin.
  ///
  /// In en, this message translates to:
  /// **'Grit bin'**
  String get catGritBin;

  /// No description provided for @catMotorcycleParking.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle parking'**
  String get catMotorcycleParking;

  /// No description provided for @catParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get catParking;

  /// No description provided for @catParkingEntrance.
  ///
  /// In en, this message translates to:
  /// **'Parking entrance'**
  String get catParkingEntrance;

  /// No description provided for @catParkingSpace.
  ///
  /// In en, this message translates to:
  /// **'Parking space'**
  String get catParkingSpace;

  /// No description provided for @catTaxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get catTaxi;

  /// No description provided for @catVehicleInspection.
  ///
  /// In en, this message translates to:
  /// **'Vehicle inspection'**
  String get catVehicleInspection;

  /// No description provided for @catWeighbridge.
  ///
  /// In en, this message translates to:
  /// **'Weighbridge'**
  String get catWeighbridge;

  /// No description provided for @catBbq.
  ///
  /// In en, this message translates to:
  /// **'BBQ'**
  String get catBbq;

  /// No description provided for @catBench.
  ///
  /// In en, this message translates to:
  /// **'Benches'**
  String get catBench;

  /// No description provided for @catCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get catCheckIn;

  /// No description provided for @catDogToilet.
  ///
  /// In en, this message translates to:
  /// **'Dog toilet'**
  String get catDogToilet;

  /// No description provided for @catDressingRoom.
  ///
  /// In en, this message translates to:
  /// **'Dressing room'**
  String get catDressingRoom;

  /// No description provided for @catDrinkingWater.
  ///
  /// In en, this message translates to:
  /// **'Water fountain'**
  String get catDrinkingWater;

  /// No description provided for @catGiveBox.
  ///
  /// In en, this message translates to:
  /// **'Give box'**
  String get catGiveBox;

  /// No description provided for @catLounge.
  ///
  /// In en, this message translates to:
  /// **'Lounge'**
  String get catLounge;

  /// No description provided for @catMailroom.
  ///
  /// In en, this message translates to:
  /// **'Mailroom'**
  String get catMailroom;

  /// No description provided for @catParcelLocker.
  ///
  /// In en, this message translates to:
  /// **'Parcel locker'**
  String get catParcelLocker;

  /// No description provided for @catShelter.
  ///
  /// In en, this message translates to:
  /// **'Shelter'**
  String get catShelter;

  /// No description provided for @catShower.
  ///
  /// In en, this message translates to:
  /// **'Shower'**
  String get catShower;

  /// No description provided for @catTelephone.
  ///
  /// In en, this message translates to:
  /// **'Telephone'**
  String get catTelephone;

  /// No description provided for @catToilets.
  ///
  /// In en, this message translates to:
  /// **'Toilets'**
  String get catToilets;

  /// No description provided for @catWaterPoint.
  ///
  /// In en, this message translates to:
  /// **'Water point'**
  String get catWaterPoint;

  /// No description provided for @catWateringPlace.
  ///
  /// In en, this message translates to:
  /// **'Watering place'**
  String get catWateringPlace;

  /// No description provided for @catGrocery.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGrocery;

  /// No description provided for @catPark.
  ///
  /// In en, this message translates to:
  /// **'Parks'**
  String get catPark;

  /// No description provided for @catHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get catHotel;

  /// No description provided for @catCollege.
  ///
  /// In en, this message translates to:
  /// **'College'**
  String get catCollege;

  /// No description provided for @catDancingSchool.
  ///
  /// In en, this message translates to:
  /// **'Dancing school'**
  String get catDancingSchool;

  /// No description provided for @catDrivingSchool.
  ///
  /// In en, this message translates to:
  /// **'Driving school'**
  String get catDrivingSchool;

  /// No description provided for @catFirstAidSchool.
  ///
  /// In en, this message translates to:
  /// **'First aid school'**
  String get catFirstAidSchool;

  /// No description provided for @catKindergarten.
  ///
  /// In en, this message translates to:
  /// **'Kindergarten'**
  String get catKindergarten;

  /// No description provided for @catLanguageSchool.
  ///
  /// In en, this message translates to:
  /// **'Language school'**
  String get catLanguageSchool;

  /// No description provided for @catLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get catLibrary;

  /// No description provided for @catMusicSchool.
  ///
  /// In en, this message translates to:
  /// **'Music school'**
  String get catMusicSchool;

  /// No description provided for @catResearchInstitute.
  ///
  /// In en, this message translates to:
  /// **'Research institute'**
  String get catResearchInstitute;

  /// No description provided for @catSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get catSchool;

  /// No description provided for @catSurfSchool.
  ///
  /// In en, this message translates to:
  /// **'Surf school'**
  String get catSurfSchool;

  /// No description provided for @catToyLibrary.
  ///
  /// In en, this message translates to:
  /// **'Toy library'**
  String get catToyLibrary;

  /// No description provided for @catTrafficPark.
  ///
  /// In en, this message translates to:
  /// **'Traffic park'**
  String get catTrafficPark;

  /// No description provided for @catTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get catTraining;

  /// No description provided for @catUniversity.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get catUniversity;

  /// No description provided for @catClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get catClinic;

  /// No description provided for @catDentist.
  ///
  /// In en, this message translates to:
  /// **'Dentist'**
  String get catDentist;

  /// No description provided for @catDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get catDoctors;

  /// No description provided for @catHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get catHospital;

  /// No description provided for @catNursingHome.
  ///
  /// In en, this message translates to:
  /// **'Nursing home'**
  String get catNursingHome;

  /// No description provided for @catPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get catPharmacy;

  /// No description provided for @catSocialFacility.
  ///
  /// In en, this message translates to:
  /// **'Social facility'**
  String get catSocialFacility;

  /// No description provided for @catVeterinary.
  ///
  /// In en, this message translates to:
  /// **'Veterinary'**
  String get catVeterinary;

  /// No description provided for @catAtm.
  ///
  /// In en, this message translates to:
  /// **'ATM'**
  String get catAtm;

  /// No description provided for @catBank.
  ///
  /// In en, this message translates to:
  /// **'Banks'**
  String get catBank;

  /// No description provided for @catBureauDeChange.
  ///
  /// In en, this message translates to:
  /// **'Bureau de change'**
  String get catBureauDeChange;

  /// No description provided for @catMoneyTransfer.
  ///
  /// In en, this message translates to:
  /// **'Money transfer'**
  String get catMoneyTransfer;

  /// No description provided for @catPaymentCentre.
  ///
  /// In en, this message translates to:
  /// **'Payment centre'**
  String get catPaymentCentre;

  /// No description provided for @catPaymentTerminal.
  ///
  /// In en, this message translates to:
  /// **'Payment terminal'**
  String get catPaymentTerminal;

  /// No description provided for @catArtsCentre.
  ///
  /// In en, this message translates to:
  /// **'Arts centre'**
  String get catArtsCentre;

  /// No description provided for @catCasino.
  ///
  /// In en, this message translates to:
  /// **'Casino'**
  String get catCasino;

  /// No description provided for @catCinema.
  ///
  /// In en, this message translates to:
  /// **'Cinema'**
  String get catCinema;

  /// No description provided for @catCommunityCentre.
  ///
  /// In en, this message translates to:
  /// **'Community centre'**
  String get catCommunityCentre;

  /// No description provided for @catConferenceCentre.
  ///
  /// In en, this message translates to:
  /// **'Conference centre'**
  String get catConferenceCentre;

  /// No description provided for @catEventsVenue.
  ///
  /// In en, this message translates to:
  /// **'Events venue'**
  String get catEventsVenue;

  /// No description provided for @catExhibitionCentre.
  ///
  /// In en, this message translates to:
  /// **'Exhibition centre'**
  String get catExhibitionCentre;

  /// No description provided for @catFountain.
  ///
  /// In en, this message translates to:
  /// **'Fountains'**
  String get catFountain;

  /// No description provided for @catGambling.
  ///
  /// In en, this message translates to:
  /// **'Gambling'**
  String get catGambling;

  /// No description provided for @catMusicVenue.
  ///
  /// In en, this message translates to:
  /// **'Music venue'**
  String get catMusicVenue;

  /// No description provided for @catNightclub.
  ///
  /// In en, this message translates to:
  /// **'Nightclub'**
  String get catNightclub;

  /// No description provided for @catPlanetarium.
  ///
  /// In en, this message translates to:
  /// **'Planetarium'**
  String get catPlanetarium;

  /// No description provided for @catPublicBookcase.
  ///
  /// In en, this message translates to:
  /// **'Public bookcase'**
  String get catPublicBookcase;

  /// No description provided for @catSocialCentre.
  ///
  /// In en, this message translates to:
  /// **'Social centre'**
  String get catSocialCentre;

  /// No description provided for @catStage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get catStage;

  /// No description provided for @catStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get catStudio;

  /// No description provided for @catTheatre.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get catTheatre;

  /// No description provided for @catCourthouse.
  ///
  /// In en, this message translates to:
  /// **'Courthouse'**
  String get catCourthouse;

  /// No description provided for @catFireStation.
  ///
  /// In en, this message translates to:
  /// **'Fire station'**
  String get catFireStation;

  /// No description provided for @catPolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get catPolice;

  /// No description provided for @catPostBox.
  ///
  /// In en, this message translates to:
  /// **'Post box'**
  String get catPostBox;

  /// No description provided for @catPostDepot.
  ///
  /// In en, this message translates to:
  /// **'Post depot'**
  String get catPostDepot;

  /// No description provided for @catPostOffice.
  ///
  /// In en, this message translates to:
  /// **'Post office'**
  String get catPostOffice;

  /// No description provided for @catPrison.
  ///
  /// In en, this message translates to:
  /// **'Prison'**
  String get catPrison;

  /// No description provided for @catRangerStation.
  ///
  /// In en, this message translates to:
  /// **'Ranger station'**
  String get catRangerStation;

  /// No description provided for @catTownhall.
  ///
  /// In en, this message translates to:
  /// **'Town hall'**
  String get catTownhall;

  /// No description provided for @catRecycling.
  ///
  /// In en, this message translates to:
  /// **'Recycling'**
  String get catRecycling;

  /// No description provided for @catSanitaryDumpStation.
  ///
  /// In en, this message translates to:
  /// **'Sanitary dump station'**
  String get catSanitaryDumpStation;

  /// No description provided for @catWasteBasket.
  ///
  /// In en, this message translates to:
  /// **'Waste basket'**
  String get catWasteBasket;

  /// No description provided for @catWasteDisposal.
  ///
  /// In en, this message translates to:
  /// **'Waste disposal'**
  String get catWasteDisposal;

  /// No description provided for @catWasteTransferStation.
  ///
  /// In en, this message translates to:
  /// **'Waste transfer station'**
  String get catWasteTransferStation;

  /// No description provided for @catAnimalBoarding.
  ///
  /// In en, this message translates to:
  /// **'Animal boarding'**
  String get catAnimalBoarding;

  /// No description provided for @catAnimalShelter.
  ///
  /// In en, this message translates to:
  /// **'Animal shelter'**
  String get catAnimalShelter;

  /// No description provided for @catAnimalTraining.
  ///
  /// In en, this message translates to:
  /// **'Animal training'**
  String get catAnimalTraining;

  /// No description provided for @catBakingOven.
  ///
  /// In en, this message translates to:
  /// **'Baking oven'**
  String get catBakingOven;

  /// No description provided for @catClock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get catClock;

  /// No description provided for @catCrematorium.
  ///
  /// In en, this message translates to:
  /// **'Crematorium'**
  String get catCrematorium;

  /// No description provided for @catDiveCentre.
  ///
  /// In en, this message translates to:
  /// **'Dive centre'**
  String get catDiveCentre;

  /// No description provided for @catFuneralHall.
  ///
  /// In en, this message translates to:
  /// **'Funeral hall'**
  String get catFuneralHall;

  /// No description provided for @catGraveYard.
  ///
  /// In en, this message translates to:
  /// **'Grave yard'**
  String get catGraveYard;

  /// No description provided for @catHuntingStand.
  ///
  /// In en, this message translates to:
  /// **'Hunting stand'**
  String get catHuntingStand;

  /// No description provided for @catHydrant.
  ///
  /// In en, this message translates to:
  /// **'Hydrant'**
  String get catHydrant;

  /// No description provided for @catInternetCafe.
  ///
  /// In en, this message translates to:
  /// **'Internet cafe'**
  String get catInternetCafe;

  /// No description provided for @catKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get catKitchen;

  /// No description provided for @catKneippWaterCure.
  ///
  /// In en, this message translates to:
  /// **'Kneipp water cure'**
  String get catKneippWaterCure;

  /// No description provided for @catLounger.
  ///
  /// In en, this message translates to:
  /// **'Lounger'**
  String get catLounger;

  /// No description provided for @catMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get catMarketplace;

  /// No description provided for @catMonastery.
  ///
  /// In en, this message translates to:
  /// **'Monastery'**
  String get catMonastery;

  /// No description provided for @catMortuary.
  ///
  /// In en, this message translates to:
  /// **'Mortuary'**
  String get catMortuary;

  /// No description provided for @catPhotoBooth.
  ///
  /// In en, this message translates to:
  /// **'Photo booth'**
  String get catPhotoBooth;

  /// No description provided for @catPlaceOfWorship.
  ///
  /// In en, this message translates to:
  /// **'Place of worship'**
  String get catPlaceOfWorship;

  /// No description provided for @catPublicBath.
  ///
  /// In en, this message translates to:
  /// **'Public bath'**
  String get catPublicBath;

  /// No description provided for @catVendingMachine.
  ///
  /// In en, this message translates to:
  /// **'Vending machine'**
  String get catVendingMachine;

  /// No description provided for @catGroupSustenance.
  ///
  /// In en, this message translates to:
  /// **'Sustenance'**
  String get catGroupSustenance;

  /// No description provided for @catGroupEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get catGroupEducation;

  /// No description provided for @catGroupTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get catGroupTransportation;

  /// No description provided for @catGroupFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get catGroupFinancial;

  /// No description provided for @catGroupHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get catGroupHealthcare;

  /// No description provided for @catGroupEntertainmentCulture.
  ///
  /// In en, this message translates to:
  /// **'Entertainment & culture'**
  String get catGroupEntertainmentCulture;

  /// No description provided for @catGroupPublicService.
  ///
  /// In en, this message translates to:
  /// **'Public service'**
  String get catGroupPublicService;

  /// No description provided for @catGroupFacilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get catGroupFacilities;

  /// No description provided for @catGroupWasteManagement.
  ///
  /// In en, this message translates to:
  /// **'Waste management'**
  String get catGroupWasteManagement;

  /// No description provided for @catGroupOtherAmenities.
  ///
  /// In en, this message translates to:
  /// **'Other amenities'**
  String get catGroupOtherAmenities;

  /// No description provided for @catGroupShopsLeisure.
  ///
  /// In en, this message translates to:
  /// **'Shops & leisure'**
  String get catGroupShopsLeisure;

  /// No description provided for @transitModeBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get transitModeBike;

  /// No description provided for @transitModeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get transitModeCar;

  /// No description provided for @transitModeBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get transitModeBus;

  /// No description provided for @transitModeCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get transitModeCoach;

  /// No description provided for @transitModeTrolleybus.
  ///
  /// In en, this message translates to:
  /// **'Trolleybus'**
  String get transitModeTrolleybus;

  /// No description provided for @transitModeTram.
  ///
  /// In en, this message translates to:
  /// **'Tram'**
  String get transitModeTram;

  /// No description provided for @transitModeSubway.
  ///
  /// In en, this message translates to:
  /// **'Subway'**
  String get transitModeSubway;

  /// No description provided for @transitModeTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get transitModeTrain;

  /// No description provided for @transitModeRegionalTrain.
  ///
  /// In en, this message translates to:
  /// **'Regional train'**
  String get transitModeRegionalTrain;

  /// No description provided for @transitModeHighSpeedTrain.
  ///
  /// In en, this message translates to:
  /// **'High-speed train'**
  String get transitModeHighSpeedTrain;

  /// No description provided for @transitModeLongDistanceTrain.
  ///
  /// In en, this message translates to:
  /// **'Long-distance train'**
  String get transitModeLongDistanceTrain;

  /// No description provided for @transitModeNightTrain.
  ///
  /// In en, this message translates to:
  /// **'Night train'**
  String get transitModeNightTrain;

  /// No description provided for @transitModeSuburbanTrain.
  ///
  /// In en, this message translates to:
  /// **'Suburban train'**
  String get transitModeSuburbanTrain;

  /// No description provided for @transitModeFerry.
  ///
  /// In en, this message translates to:
  /// **'Ferry'**
  String get transitModeFerry;

  /// No description provided for @transitModeCableCar.
  ///
  /// In en, this message translates to:
  /// **'Cable car'**
  String get transitModeCableCar;

  /// No description provided for @transitModeAerialLift.
  ///
  /// In en, this message translates to:
  /// **'Aerial lift'**
  String get transitModeAerialLift;

  /// No description provided for @transitModeFunicular.
  ///
  /// In en, this message translates to:
  /// **'Funicular'**
  String get transitModeFunicular;

  /// No description provided for @transitModeMonorail.
  ///
  /// In en, this message translates to:
  /// **'Monorail'**
  String get transitModeMonorail;

  /// No description provided for @pedestrianFoot.
  ///
  /// In en, this message translates to:
  /// **'Foot'**
  String get pedestrianFoot;

  /// No description provided for @pedestrianWheelchair.
  ///
  /// In en, this message translates to:
  /// **'Wheelchair'**
  String get pedestrianWheelchair;

  /// No description provided for @pedestrianBlind.
  ///
  /// In en, this message translates to:
  /// **'Blind'**
  String get pedestrianBlind;

  /// No description provided for @bicycleRoad.
  ///
  /// In en, this message translates to:
  /// **'Road'**
  String get bicycleRoad;

  /// No description provided for @bicycleHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get bicycleHybrid;

  /// No description provided for @bicycleCross.
  ///
  /// In en, this message translates to:
  /// **'Cross'**
  String get bicycleCross;

  /// No description provided for @bicycleMountain.
  ///
  /// In en, this message translates to:
  /// **'Mountain'**
  String get bicycleMountain;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @hoursClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get hoursClosed;

  /// No description provided for @hours24.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get hours24;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get paymentCoins;

  /// No description provided for @paymentBanknotes.
  ///
  /// In en, this message translates to:
  /// **'Banknotes'**
  String get paymentBanknotes;

  /// No description provided for @paymentCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get paymentCheque;

  /// No description provided for @paymentContactless.
  ///
  /// In en, this message translates to:
  /// **'Contactless'**
  String get paymentContactless;

  /// No description provided for @paymentQrCode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get paymentQrCode;

  /// No description provided for @paymentMembershipCard.
  ///
  /// In en, this message translates to:
  /// **'Membership card'**
  String get paymentMembershipCard;

  /// No description provided for @paymentElectronicPurse.
  ///
  /// In en, this message translates to:
  /// **'Electronic purse'**
  String get paymentElectronicPurse;

  /// No description provided for @paymentStoredValueCard.
  ///
  /// In en, this message translates to:
  /// **'Stored-value card'**
  String get paymentStoredValueCard;

  /// No description provided for @paymentFuelCards.
  ///
  /// In en, this message translates to:
  /// **'Fuel cards'**
  String get paymentFuelCards;

  /// No description provided for @voiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Voice search'**
  String get voiceSearch;

  /// No description provided for @assistantListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get assistantListening;

  /// No description provided for @assistantThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get assistantThinking;

  /// No description provided for @assistantSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking…'**
  String get assistantSpeaking;

  /// No description provided for @assistantRunningTool.
  ///
  /// In en, this message translates to:
  /// **'Running {name}…'**
  String assistantRunningTool(String name);

  /// No description provided for @assistantTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type a request'**
  String get assistantTypeHint;

  /// No description provided for @assistantSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// No description provided for @assistantError.
  ///
  /// In en, this message translates to:
  /// **'The assistant is unavailable'**
  String get assistantError;

  /// No description provided for @assistantProviderMissing.
  ///
  /// In en, this message translates to:
  /// **'Add an inference provider in Settings to use the voice assistant.'**
  String get assistantProviderMissing;

  /// No description provided for @assistantOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get assistantOpenSettings;

  /// No description provided for @assistantMicStart.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get assistantMicStart;

  /// No description provided for @assistantMicStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get assistantMicStop;

  /// No description provided for @assistantVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available here — type instead.'**
  String get assistantVoiceUnavailable;

  /// No description provided for @assistantSetUpVoice.
  ///
  /// In en, this message translates to:
  /// **'Set up voice'**
  String get assistantSetUpVoice;

  /// No description provided for @settingsAiVoiceModel.
  ///
  /// In en, this message translates to:
  /// **'Voice model'**
  String get settingsAiVoiceModel;

  /// No description provided for @speechModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline voice model'**
  String get speechModelTitle;

  /// No description provided for @speechModelIntro.
  ///
  /// In en, this message translates to:
  /// **'Speech is transcribed on this device, so nothing you say leaves the phone. Only the transcribed text is sent to your inference provider.'**
  String get speechModelIntro;

  /// No description provided for @speechModelNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get speechModelNotInstalled;

  /// No description provided for @speechModelInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get speechModelInstalled;

  /// No description provided for @speechModelCredit.
  ///
  /// In en, this message translates to:
  /// **'Fluid Speech Mini by FluidVoice · CC BY 4.0'**
  String get speechModelCredit;

  /// No description provided for @speechKindRuntime.
  ///
  /// In en, this message translates to:
  /// **'Speech engine'**
  String get speechKindRuntime;

  /// No description provided for @speechKindMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone access'**
  String get speechKindMicrophone;

  /// No description provided for @speechKindStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage space'**
  String get speechKindStorage;

  /// No description provided for @speechKindNetwork.
  ///
  /// In en, this message translates to:
  /// **'Download source'**
  String get speechKindNetwork;

  /// No description provided for @speechKindModel.
  ///
  /// In en, this message translates to:
  /// **'Model file'**
  String get speechKindModel;

  /// No description provided for @speechStatePass.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get speechStatePass;

  /// No description provided for @speechStateWarn.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get speechStateWarn;

  /// No description provided for @speechStateFail.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get speechStateFail;

  /// No description provided for @speechStateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get speechStateUnknown;

  /// No description provided for @speechMicrophoneDenied.
  ///
  /// In en, this message translates to:
  /// **'Not granted'**
  String get speechMicrophoneDenied;

  /// No description provided for @speechStorageFree.
  ///
  /// In en, this message translates to:
  /// **'{size} free'**
  String speechStorageFree(String size);

  /// No description provided for @speechStorageNeeded.
  ///
  /// In en, this message translates to:
  /// **'{size} needed'**
  String speechStorageNeeded(String size);

  /// No description provided for @speechRuntimeMissingNote.
  ///
  /// In en, this message translates to:
  /// **'This build has no on-device speech engine yet, so voice input cannot run. You can still download the model so it is ready.'**
  String get speechRuntimeMissingNote;

  /// No description provided for @speechDownload.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get speechDownload;

  /// No description provided for @speechResume.
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get speechResume;

  /// No description provided for @speechCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get speechCancel;

  /// No description provided for @speechRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove model'**
  String get speechRemove;

  /// No description provided for @speechDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get speechDownloading;

  /// No description provided for @speechProgress.
  ///
  /// In en, this message translates to:
  /// **'{received} of {total}'**
  String speechProgress(String received, String total);

  /// No description provided for @settingsAiSection.
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get settingsAiSection;

  /// No description provided for @settingsAiProvider.
  ///
  /// In en, this message translates to:
  /// **'Inference provider'**
  String get settingsAiProvider;

  /// No description provided for @settingsAiProviderNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get settingsAiProviderNotConfigured;

  /// No description provided for @settingsAiProviderSummary.
  ///
  /// In en, this message translates to:
  /// **'{model} · {host}'**
  String settingsAiProviderSummary(String model, String host);

  /// No description provided for @settingsAiVoiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Voice search'**
  String get settingsAiVoiceSearch;

  /// No description provided for @settingsAiVoiceSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone in the search bar and talk: the assistant can search and drive the map for you.'**
  String get settingsAiVoiceSearchSubtitle;

  /// No description provided for @settingsAiProviderIntro.
  ///
  /// In en, this message translates to:
  /// **'Point the assistant at any OpenAI-compatible chat endpoint. Enter its base URL, the model id and, if it needs one, an API key.'**
  String get settingsAiProviderIntro;

  /// No description provided for @settingsAiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get settingsAiBaseUrl;

  /// No description provided for @settingsAiBaseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://api.example.com/v1'**
  String get settingsAiBaseUrlHint;

  /// No description provided for @settingsAiModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get settingsAiModel;

  /// No description provided for @settingsAiModelHint.
  ///
  /// In en, this message translates to:
  /// **'gpt-4o-mini'**
  String get settingsAiModelHint;

  /// No description provided for @settingsAiApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get settingsAiApiKey;

  /// No description provided for @settingsAiApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get settingsAiApiKeyHint;

  /// No description provided for @settingsAiSystemPrompt.
  ///
  /// In en, this message translates to:
  /// **'System prompt'**
  String get settingsAiSystemPrompt;

  /// No description provided for @settingsAiSystemPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Optional instructions for the assistant'**
  String get settingsAiSystemPromptHint;

  /// No description provided for @settingsAiSaved.
  ///
  /// In en, this message translates to:
  /// **'Inference provider saved'**
  String get settingsAiSaved;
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
