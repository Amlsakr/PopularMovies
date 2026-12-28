import 'package:popular_movies/l10n/app_localizations.dart';

String localizeMessage(String message, AppLocalizations locale) {
  return switch (message) {
    AppString.authCancelled => locale.authCancelled,
    AppString.authFailedToOpenBrowser => locale.authFailedToOpenBrowser,
    AppString.authInvalidSession => locale.authInvalidSession,
    AppString.authSessionExpired => locale.authSessionExpired,
    AppString.authTokenExpired => locale.authTokenExpired,
    AppString.noInternetConnection => locale.noInternetConnection,
    AppString.serverError => locale.serverError,
    AppString.authFailed => locale.authFailed,
    AppString.connectionTimedOut => locale.connectionTimedOut,
    AppString.unknownError => locale.unknownError,
    AppString.failedToLoadMovieDetails => locale.failedToLoadMovieDetails,
    AppString.failedToLoadTvShowDetails => locale.failedToLoadTvShowDetails,
    AppString.failedToLoadMovies => locale.failedToLoadMovies,
    AppString.failedToLoadGenres => locale.failedToLoadGenres,
    AppString.failedToLoadTvShows => locale.failedToLoadTvShows,
    AppString.failedToLoadSearchResults => locale.failedToLoadSearchResults,
    AppString.failedToLoadFavorites => locale.failedToLoadFavorites,
    AppString.failedToLoadWatchlist => locale.failedToLoadWatchlist,
    AppString.cleanupFailed => locale.cleanupFailed,
    _ => message,
  };
}

/// Stable failure messages and compatibility defaults used by existing callers.
/// Visible copy belongs in the ARB catalogs.
abstract final class AppString {
  static const String failedToLoadMovies = 'movies_load_failure';
  static const String failedToLoadGenres = 'genres_load_failure';
  static const String cleanupFailed = 'cleanup_failure';
  static const String signIn = 'Sign in';
  static const String signUp = 'Sign up';
  static const String asGuest = 'As Guest';
  static const String cancel = 'Cancel';
  static const String authCancelled =
      'Authorization was cancelled. Approve access on TMDB to sign in.';
  static const String authFailedToOpenBrowser =
      'Could not open TMDB in your browser.';
  static const String authInvalidSession =
      'Unable to complete TMDB sign-in. Please try again.';
  static const String authSessionExpired =
      'Your TMDB session expired. Please sign in again.';
  static const String authTokenExpired =
      'Authorization link expired. Please try signing in again.';
  static const String authSignUpPromptTitle =
      'Finish creating your TMDB account';
  static const String authSignUpPromptBody =
      'After creating and verifying your account on TMDB, return here and tap Sign in to authorize Prandana.';
  static const String authBrowsingAsGuest = 'Browsing as Guest';
  static const String pageNotFound = 'Page not found';
  static const String dismiss = 'Dismiss';
  static const String retry = 'Retry';
  static const String failedToLoadTvShows = 'Failed to load TV shows';
  static const String noInternetConnection = 'No internet connection';
  static const String serverError = 'Server error occurred';
  static const String authFailed = 'Authentication failed';
  static const String connectionTimedOut = 'Connection timed out';
  static const String unknownError = 'An unexpected error occurred';
  static const String toggleFavorite = 'Toggle favorite';
  static const String collectionLabel = 'Collection';
  static const String productionLabel = 'Production';
  static const String visitHomepage = 'Visit Homepage';
  static const String notAvailable = 'N/A';
  static const String compactThousandSuffix = 'k';
  static const String compactMillionSuffix = 'M';
  static const String middleDotSeparator = ' \u00B7 ';
  static const String failedToLoadMovieDetails = 'Failed to load movie details';
  static const String latestRunLabel = 'Latest Ep Run';
  static const String createdByLabel = 'Created by';
  static const String networksLabel = 'Networks';
  static const String addToWatchlist = 'Add to Watchlist';
  static const String inWatchlist = 'In Watchlist';
  static const String noTvOverviewAvailable =
      'No storyline available for this TV show yet.';
  static const String failedToLoadTvShowDetails =
      'Failed to load TV show details';
  static const String reviewSingularSuffix = ' review';
  static const String reviewsPluralSuffix = ' reviews';
  static const String finaleLabel = 'Finale';
  static const String starPrefix = '\u2605 ';
  static const String resetFilters = 'Reset';
  static const String searchingLabel = 'Searching...';
  static const String noSearchResultsTitle = 'No matches found';
  static const String failedToLoadSearchResults =
      'Failed to load search results';
  static const String failedToLoadFavorites = 'Failed to load favorites';
  static const String failedToLoadWatchlist = 'Failed to load watchlist';
}
