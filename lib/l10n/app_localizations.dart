import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appLogo.
  ///
  /// In en, this message translates to:
  /// **'App logo'**
  String get appLogo;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PRANDANA'**
  String get appTitle;

  /// No description provided for @pr.
  ///
  /// In en, this message translates to:
  /// **'PR'**
  String get pr;

  /// No description provided for @a.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get a;

  /// No description provided for @ndana.
  ///
  /// In en, this message translates to:
  /// **'NDANA'**
  String get ndana;

  /// No description provided for @byCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you get access to an unlimited number of movies'**
  String get byCreatingAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @facebookSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Facebook'**
  String get facebookSignIn;

  /// No description provided for @asGuest.
  ///
  /// In en, this message translates to:
  /// **'As Guest'**
  String get asGuest;

  /// No description provided for @facebookSignInComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Facebook sign-in coming soon'**
  String get facebookSignInComingSoon;

  /// No description provided for @authWaitingForTmdbApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for TMDB authorization...'**
  String get authWaitingForTmdbApproval;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @authCancelled.
  ///
  /// In en, this message translates to:
  /// **'Authorization was cancelled. Approve access on TMDB to sign in.'**
  String get authCancelled;

  /// No description provided for @authFailedToOpenBrowser.
  ///
  /// In en, this message translates to:
  /// **'Could not open TMDB in your browser.'**
  String get authFailedToOpenBrowser;

  /// No description provided for @authInvalidSession.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete TMDB sign-in. Please try again.'**
  String get authInvalidSession;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your TMDB session expired. Please sign in again.'**
  String get authSessionExpired;

  /// No description provided for @authTokenExpired.
  ///
  /// In en, this message translates to:
  /// **'Authorization link expired. Please try signing in again.'**
  String get authTokenExpired;

  /// No description provided for @authSignUpPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish creating your TMDB account'**
  String get authSignUpPromptTitle;

  /// No description provided for @authSignUpPromptBody.
  ///
  /// In en, this message translates to:
  /// **'After creating and verifying your account on TMDB, return here and tap Sign in to authorize Prandana.'**
  String get authSignUpPromptBody;

  /// No description provided for @authSignInWithTmdb.
  ///
  /// In en, this message translates to:
  /// **'Sign in with TMDB'**
  String get authSignInWithTmdb;

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// No description provided for @authSignedInWithTmdb.
  ///
  /// In en, this message translates to:
  /// **'Signed in with TMDB'**
  String get authSignedInWithTmdb;

  /// No description provided for @authBrowsingAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browsing as Guest'**
  String get authBrowsingAsGuest;

  /// No description provided for @authGuestProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your TMDB account to connect your profile.'**
  String get authGuestProfileHint;

  /// No description provided for @authTmdbAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'TMDB Account'**
  String get authTmdbAccountTitle;

  /// No description provided for @authLoadingAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading account details...'**
  String get authLoadingAccountDetails;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @moviesLabel.
  ///
  /// In en, this message translates to:
  /// **'MOVIES'**
  String get moviesLabel;

  /// No description provided for @whatWouldYouLikeToSee.
  ///
  /// In en, this message translates to:
  /// **'What would you like to see today?'**
  String get whatWouldYouLikeToSee;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get popular;

  /// No description provided for @topRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get topRated;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get nowPlaying;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @genreAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get genreAll;

  /// No description provided for @genreDrama.
  ///
  /// In en, this message translates to:
  /// **'Drama'**
  String get genreDrama;

  /// No description provided for @genreThriller.
  ///
  /// In en, this message translates to:
  /// **'Thriller'**
  String get genreThriller;

  /// No description provided for @genreSciFi.
  ///
  /// In en, this message translates to:
  /// **'Sci-Fi'**
  String get genreSciFi;

  /// No description provided for @popularTvShows.
  ///
  /// In en, this message translates to:
  /// **'Popular TV Shows'**
  String get popularTvShows;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @searchMovies.
  ///
  /// In en, this message translates to:
  /// **'Search movies and TV shows'**
  String get searchMovies;

  /// No description provided for @searchMoviesOrTvHint.
  ///
  /// In en, this message translates to:
  /// **'Search movies or TV shows...'**
  String get searchMoviesOrTvHint;

  /// No description provided for @noMoviesFound.
  ///
  /// In en, this message translates to:
  /// **'No movies match your filter'**
  String get noMoviesFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @failedToLoadTvShows.
  ///
  /// In en, this message translates to:
  /// **'Failed to load TV shows'**
  String get failedToLoadTvShows;

  /// No description provided for @noTvShowsFound.
  ///
  /// In en, this message translates to:
  /// **'No TV shows found'**
  String get noTvShowsFound;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error occurred'**
  String get serverError;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get authFailed;

  /// No description provided for @connectionTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out'**
  String get connectionTimedOut;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get unknownError;

  /// No description provided for @movieDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Movie Details'**
  String get movieDetailsTitle;

  /// No description provided for @backToMovies.
  ///
  /// In en, this message translates to:
  /// **'Back to movies'**
  String get backToMovies;

  /// No description provided for @toggleFavorite.
  ///
  /// In en, this message translates to:
  /// **'Toggle favorite'**
  String get toggleFavorite;

  /// No description provided for @lengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get lengthLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Language'**
  String get languageLabel;

  /// No description provided for @reviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsLabel;

  /// No description provided for @overviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewHeading;

  /// No description provided for @noOverviewAvailable.
  ///
  /// In en, this message translates to:
  /// **'No storyline available for this movie yet.'**
  String get noOverviewAvailable;

  /// No description provided for @collectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionLabel;

  /// No description provided for @productionLabel.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get productionLabel;

  /// No description provided for @visitHomepage.
  ///
  /// In en, this message translates to:
  /// **'Visit Homepage'**
  String get visitHomepage;

  /// No description provided for @shareMovie.
  ///
  /// In en, this message translates to:
  /// **'Share movie'**
  String get shareMovie;

  /// No description provided for @linkCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Movie link copied to clipboard'**
  String get linkCopiedToClipboard;

  /// No description provided for @homepageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Homepage not available'**
  String get homepageUnavailable;

  /// No description provided for @adultBadge.
  ///
  /// In en, this message translates to:
  /// **'18+'**
  String get adultBadge;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hoursShort;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minutesShort;

  /// No description provided for @compactThousandSuffix.
  ///
  /// In en, this message translates to:
  /// **'k'**
  String get compactThousandSuffix;

  /// No description provided for @compactMillionSuffix.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get compactMillionSuffix;

  /// No description provided for @middleDotSeparator.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get middleDotSeparator;

  /// No description provided for @shareSeparator.
  ///
  /// In en, this message translates to:
  /// **' — '**
  String get shareSeparator;

  /// No description provided for @tmdbMovieWebPrefix.
  ///
  /// In en, this message translates to:
  /// **'https://www.themoviedb.org/movie/'**
  String get tmdbMovieWebPrefix;

  /// No description provided for @failedToLoadMovieDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load movie details'**
  String get failedToLoadMovieDetails;

  /// No description provided for @tvShowDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'TV Show Details'**
  String get tvShowDetailsTitle;

  /// No description provided for @backToTvShows.
  ///
  /// In en, this message translates to:
  /// **'Back to TV shows'**
  String get backToTvShows;

  /// No description provided for @seasonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get seasonsLabel;

  /// No description provided for @episodesLabel.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodesLabel;

  /// No description provided for @episodeRunLabel.
  ///
  /// In en, this message translates to:
  /// **'Episode Run'**
  String get episodeRunLabel;

  /// No description provided for @latestRunLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest Ep Run'**
  String get latestRunLabel;

  /// No description provided for @seasonsHeading.
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get seasonsHeading;

  /// No description provided for @createdByLabel.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get createdByLabel;

  /// No description provided for @networksLabel.
  ///
  /// In en, this message translates to:
  /// **'Networks'**
  String get networksLabel;

  /// No description provided for @addToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to Watchlist'**
  String get addToWatchlist;

  /// No description provided for @inWatchlist.
  ///
  /// In en, this message translates to:
  /// **'In Watchlist'**
  String get inWatchlist;

  /// No description provided for @shareTvShow.
  ///
  /// In en, this message translates to:
  /// **'Share TV show'**
  String get shareTvShow;

  /// No description provided for @tvLinkCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'TV show link copied to clipboard'**
  String get tvLinkCopiedToClipboard;

  /// No description provided for @noTvOverviewAvailable.
  ///
  /// In en, this message translates to:
  /// **'No storyline available for this TV show yet.'**
  String get noTvOverviewAvailable;

  /// No description provided for @failedToLoadTvShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load TV show details'**
  String get failedToLoadTvShowDetails;

  /// No description provided for @tmdbTvWebPrefix.
  ///
  /// In en, this message translates to:
  /// **'https://www.themoviedb.org/tv/'**
  String get tmdbTvWebPrefix;

  /// No description provided for @reviewSingularSuffix.
  ///
  /// In en, this message translates to:
  /// **' review'**
  String get reviewSingularSuffix;

  /// No description provided for @reviewsPluralSuffix.
  ///
  /// In en, this message translates to:
  /// **' reviews'**
  String get reviewsPluralSuffix;

  /// No description provided for @episodeSingularSuffix.
  ///
  /// In en, this message translates to:
  /// **' episode'**
  String get episodeSingularSuffix;

  /// No description provided for @episodesPluralSuffix.
  ///
  /// In en, this message translates to:
  /// **' episodes'**
  String get episodesPluralSuffix;

  /// No description provided for @finaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Finale'**
  String get finaleLabel;

  /// No description provided for @seriesFinaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Series Finale'**
  String get seriesFinaleLabel;

  /// No description provided for @seasonFinaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Season Finale'**
  String get seasonFinaleLabel;

  /// No description provided for @latestEpisodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest Episode'**
  String get latestEpisodeLabel;

  /// No description provided for @nextEpisodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Episode'**
  String get nextEpisodeLabel;

  /// No description provided for @specialsLabel.
  ///
  /// In en, this message translates to:
  /// **'Specials'**
  String get specialsLabel;

  /// No description provided for @seasonFallbackPrefix.
  ///
  /// In en, this message translates to:
  /// **'Season '**
  String get seasonFallbackPrefix;

  /// No description provided for @seasonShortPrefix.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get seasonShortPrefix;

  /// No description provided for @episodeShortPrefix.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get episodeShortPrefix;

  /// No description provided for @spaceSeparator.
  ///
  /// In en, this message translates to:
  /// **' '**
  String get spaceSeparator;

  /// No description provided for @presentLabel.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get presentLabel;

  /// No description provided for @enDashSeparator.
  ///
  /// In en, this message translates to:
  /// **' – '**
  String get enDashSeparator;

  /// No description provided for @starPrefix.
  ///
  /// In en, this message translates to:
  /// **'★ '**
  String get starPrefix;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searchFiltersLabel.
  ///
  /// In en, this message translates to:
  /// **'Search filters'**
  String get searchFiltersLabel;

  /// No description provided for @searchFilterMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get searchFilterMovies;

  /// No description provided for @searchFilterTvShows.
  ///
  /// In en, this message translates to:
  /// **'TV Shows'**
  String get searchFilterTvShows;

  /// No description provided for @searchBadgeMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get searchBadgeMovie;

  /// No description provided for @searchBadgeTvShow.
  ///
  /// In en, this message translates to:
  /// **'TV Show'**
  String get searchBadgeTvShow;

  /// No description provided for @anyYear.
  ///
  /// In en, this message translates to:
  /// **'Any Year'**
  String get anyYear;

  /// No description provided for @selectReleaseYear.
  ///
  /// In en, this message translates to:
  /// **'Select Release Year'**
  String get selectReleaseYear;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @searchingLabel.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searchingLabel;

  /// No description provided for @resultSingularSuffix.
  ///
  /// In en, this message translates to:
  /// **' result'**
  String get resultSingularSuffix;

  /// No description provided for @resultsPluralSuffix.
  ///
  /// In en, this message translates to:
  /// **' results'**
  String get resultsPluralSuffix;

  /// No description provided for @seasonSingularSuffix.
  ///
  /// In en, this message translates to:
  /// **' Season'**
  String get seasonSingularSuffix;

  /// No description provided for @seasonsPluralSuffix.
  ///
  /// In en, this message translates to:
  /// **' Seasons'**
  String get seasonsPluralSuffix;

  /// No description provided for @noSearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noSearchResultsTitle;

  /// No description provided for @noSearchResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search keywords, media type, or release year filter.'**
  String get noSearchResultsSubtitle;

  /// No description provided for @failedToLoadSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Failed to load search results'**
  String get failedToLoadSearchResults;

  /// No description provided for @favoritePrefix.
  ///
  /// In en, this message translates to:
  /// **'Favorite '**
  String get favoritePrefix;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @closeSettings.
  ///
  /// In en, this message translates to:
  /// **'Close settings'**
  String get closeSettings;

  /// No description provided for @profilePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhotoLabel;

  /// No description provided for @profilePhotoManagedOnTmdb.
  ///
  /// In en, this message translates to:
  /// **'Profile photo is managed on TMDB'**
  String get profilePhotoManagedOnTmdb;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @accountIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Account ID'**
  String get accountIdLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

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

  /// No description provided for @languageSettingLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSettingLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in with TMDB again to access your account.'**
  String get signOutConfirmBody;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{formattedCount} results}}'**
  String resultsCount(int count, String formattedCount);

  /// No description provided for @seasonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Season} other{{count} Seasons}}'**
  String seasonsCount(int count);

  /// No description provided for @episodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode} other{{count} episodes}}'**
  String episodesCount(int count);

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{formattedCount} reviews}}'**
  String reviewsCount(int count, String formattedCount);

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @runtimeHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String runtimeHoursMinutes(String hours, String minutes);

  /// No description provided for @runtimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String runtimeMinutes(String minutes);

  /// No description provided for @seasonNumber.
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String seasonNumber(String number);

  /// No description provided for @seasonCode.
  ///
  /// In en, this message translates to:
  /// **'S{number}'**
  String seasonCode(String number);

  /// No description provided for @episodeCode.
  ///
  /// In en, this message translates to:
  /// **'E{number}'**
  String episodeCode(String number);

  /// No description provided for @favoriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorite {title}'**
  String favoriteTitle(String title);

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String dateRange(String start, String end);

  /// No description provided for @failedToLoadMovies.
  ///
  /// In en, this message translates to:
  /// **'Failed to load movies'**
  String get failedToLoadMovies;

  /// No description provided for @failedToLoadGenres.
  ///
  /// In en, this message translates to:
  /// **'Failed to load genres'**
  String get failedToLoadGenres;

  /// No description provided for @cleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Local sign-out cleanup is incomplete. Please restart the app to retry.'**
  String get cleanupFailed;

  /// No description provided for @languageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save language preference'**
  String get languageSaveFailed;

  /// No description provided for @mediaReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get mediaReleased;

  /// No description provided for @mediaRumored.
  ///
  /// In en, this message translates to:
  /// **'Rumored'**
  String get mediaRumored;

  /// No description provided for @mediaPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get mediaPlanned;

  /// No description provided for @mediaInProduction.
  ///
  /// In en, this message translates to:
  /// **'In Production'**
  String get mediaInProduction;

  /// No description provided for @mediaPostProduction.
  ///
  /// In en, this message translates to:
  /// **'Post Production'**
  String get mediaPostProduction;

  /// No description provided for @mediaCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get mediaCanceled;

  /// No description provided for @mediaReturningSeries.
  ///
  /// In en, this message translates to:
  /// **'Returning Series'**
  String get mediaReturningSeries;

  /// No description provided for @mediaEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get mediaEnded;

  /// No description provided for @mediaPilot.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get mediaPilot;

  /// No description provided for @mediaScripted.
  ///
  /// In en, this message translates to:
  /// **'Scripted'**
  String get mediaScripted;

  /// No description provided for @mediaReality.
  ///
  /// In en, this message translates to:
  /// **'Reality'**
  String get mediaReality;

  /// No description provided for @mediaDocumentary.
  ///
  /// In en, this message translates to:
  /// **'Documentary'**
  String get mediaDocumentary;

  /// No description provided for @mediaNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get mediaNews;

  /// No description provided for @mediaTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk Show'**
  String get mediaTalk;

  /// No description provided for @mediaShowVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get mediaShowVideo;

  /// No description provided for @mediaMiniseries.
  ///
  /// In en, this message translates to:
  /// **'Miniseries'**
  String get mediaMiniseries;

  /// No description provided for @mediaSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get mediaSpecial;

  /// No description provided for @spokenEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get spokenEn;

  /// No description provided for @spokenAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get spokenAr;

  /// No description provided for @spokenFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get spokenFr;

  /// No description provided for @spokenDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get spokenDe;

  /// No description provided for @spokenIt.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get spokenIt;

  /// No description provided for @spokenEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spokenEs;

  /// No description provided for @spokenKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get spokenKo;

  /// No description provided for @spokenJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get spokenJa;

  /// No description provided for @spokenZh.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get spokenZh;

  /// No description provided for @spokenHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get spokenHi;

  /// No description provided for @spokenTr.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get spokenTr;

  /// No description provided for @spokenPt.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get spokenPt;

  /// No description provided for @spokenRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get spokenRu;

  /// No description provided for @tvShowsTitle.
  ///
  /// In en, this message translates to:
  /// **'TV Shows'**
  String get tvShowsTitle;

  /// No description provided for @searchTvShows.
  ///
  /// In en, this message translates to:
  /// **'Search TV shows'**
  String get searchTvShows;

  /// No description provided for @tvSeriesListsLabel.
  ///
  /// In en, this message translates to:
  /// **'TV series lists'**
  String get tvSeriesListsLabel;

  /// No description provided for @airingToday.
  ///
  /// In en, this message translates to:
  /// **'Airing Today'**
  String get airingToday;

  /// No description provided for @onTheAir.
  ///
  /// In en, this message translates to:
  /// **'On The Air'**
  String get onTheAir;

  /// No description provided for @seriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 series} other{{formattedCount} series}}'**
  String seriesCount(int count, String formattedCount);

  /// No description provided for @favoritesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'FAVORITES'**
  String get favoritesEyebrow;

  /// No description provided for @yourFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Favorites'**
  String get yourFavoritesTitle;

  /// No description provided for @favoritesMediaTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Favorite media type'**
  String get favoritesMediaTypeLabel;

  /// No description provided for @favoritesSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 saved} =1{1 saved} other{{formattedCount} saved}}'**
  String favoritesSavedCount(int count, String formattedCount);

  /// No description provided for @removeFavoriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from favorites'**
  String removeFavoriteTitle(String title);

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed {title} from favorites'**
  String removedFromFavorites(String title);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @noFavoriteMoviesTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorite movies yet'**
  String get noFavoriteMoviesTitle;

  /// No description provided for @noFavoriteMoviesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any movie to save it here for quick access.'**
  String get noFavoriteMoviesSubtitle;

  /// No description provided for @noFavoriteTvShowsTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorite TV shows yet'**
  String get noFavoriteTvShowsTitle;

  /// No description provided for @noFavoriteTvShowsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any TV show to save it here for quick access.'**
  String get noFavoriteTvShowsSubtitle;

  /// No description provided for @exploreMovies.
  ///
  /// In en, this message translates to:
  /// **'Explore Movies'**
  String get exploreMovies;

  /// No description provided for @exploreTvShows.
  ///
  /// In en, this message translates to:
  /// **'Explore TV Shows'**
  String get exploreTvShows;

  /// No description provided for @failedToLoadFavorites.
  ///
  /// In en, this message translates to:
  /// **'Failed to load favorites'**
  String get failedToLoadFavorites;

  /// No description provided for @mergeGuestFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep guest favorites?'**
  String get mergeGuestFavoritesTitle;

  /// No description provided for @mergeGuestFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You saved 1 title while browsing as a guest. Would you like to add it to your TMDB account?} other{You saved {formattedCount} titles while browsing as a guest. Would you like to add them to your TMDB account?}}'**
  String mergeGuestFavoritesBody(int count, String formattedCount);

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @guestFavoriteSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved locally. Sign in with TMDB to sync across devices.'**
  String get guestFavoriteSavedLocally;

  /// No description provided for @navWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get navWatchlist;

  /// No description provided for @watchlistEyebrow.
  ///
  /// In en, this message translates to:
  /// **'WATCHLIST'**
  String get watchlistEyebrow;

  /// No description provided for @yourWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Watchlist'**
  String get yourWatchlistTitle;

  /// No description provided for @watchlistMediaTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Watchlist media type'**
  String get watchlistMediaTypeLabel;

  /// No description provided for @watchlistCountToWatch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 to watch} =1{1 to watch} other{{formattedCount} to watch}}'**
  String watchlistCountToWatch(int count, String formattedCount);

  /// No description provided for @discoverMore.
  ///
  /// In en, this message translates to:
  /// **'Discover more'**
  String get discoverMore;

  /// No description provided for @addedToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Added to watchlist'**
  String get addedToWatchlist;

  /// No description provided for @removedFromWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Removed from watchlist'**
  String get removedFromWatchlist;

  /// No description provided for @removeFromWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from watchlist'**
  String removeFromWatchlistTitle(String title);

  /// No description provided for @addToWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {title} to watchlist'**
  String addToWatchlistTitle(String title);

  /// No description provided for @noWatchlistMoviesTitle.
  ///
  /// In en, this message translates to:
  /// **'No movies in your watchlist'**
  String get noWatchlistMoviesTitle;

  /// No description provided for @noWatchlistMoviesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any movie to save it to watch later.'**
  String get noWatchlistMoviesSubtitle;

  /// No description provided for @noWatchlistTvShowsTitle.
  ///
  /// In en, this message translates to:
  /// **'No TV shows in your watchlist'**
  String get noWatchlistTvShowsTitle;

  /// No description provided for @noWatchlistTvShowsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any TV show to save it to watch later.'**
  String get noWatchlistTvShowsSubtitle;

  /// No description provided for @failedToLoadWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Failed to load watchlist'**
  String get failedToLoadWatchlist;

  /// No description provided for @watchlistUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update watchlist. Please try again.'**
  String get watchlistUpdateFailed;

  /// No description provided for @watchlistSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use Watchlist'**
  String get watchlistSignInTitle;

  /// No description provided for @watchlistSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your TMDB account to save movies and TV shows to your watchlist.'**
  String get watchlistSignInBody;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
