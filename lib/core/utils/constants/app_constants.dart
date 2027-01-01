import 'dart:ui' show Offset;

abstract final class AppConstants {
  static const double elevation2 = 2;
  static const double elevation8 = 8;
  static const double glassBlurSigma = 10;
  static const double cardBorderOpacity = 0.5;
  static const double dividerOpacity = 0.6;
  static const double searchHintTextOpacity = 0.7;
  static const double inactiveResetOpacity = 0.65;
  static const double authButtonDisabledOpacity = 0.8;
  static const double avatarFallbackIconRatio = 0.55;
  static const double statusMessageLineHeight = 1.4;
  static const double headerScrimOpacity = 0.2;
  static const double backdropTopScrimOpacity = 0.55;
  static const double backdropBottomFadeOpacity = 0.88;
  static const double adultBadgeBackgroundOpacity = 0.14;
  static const double posterFallbackIconOpacity = 0.7;
  static const double shimmerHighlightOpacity = 0.45;
  static const double accentShadowOpacity = 0.35;
  static const double buttonPressScale = 0.97;
  static const double iconButtonPressScale = 0.92;
  static const double shareButtonPressScale = 0.95;
  static const double headlineLineHeight = 1.2;
  static const double bodyLineHeight = 1.48;

  static const Offset detailsEntranceOffset = Offset(0, 0.16);

  static const Duration entranceDuration = Duration(milliseconds: 450);
  static const Duration entranceStep = Duration(milliseconds: 90);
  static const Duration routeTransitionDuration = Duration(milliseconds: 500);
  static const Duration pressScaleDuration = Duration(milliseconds: 120);
  static const Duration stateTransitionDuration = Duration(milliseconds: 150);
  static const Duration iconSwitchDuration = Duration(milliseconds: 180);
  static const Duration homeNavTransitionDuration = Duration(milliseconds: 200);
  static const Duration favoriteSwitchDuration = Duration(milliseconds: 220);
  static const Duration searchExpandDuration = Duration(milliseconds: 220);
  static const Duration shimmerDuration = Duration(milliseconds: 1200);
  static const Duration searchDebounceDuration = Duration(milliseconds: 350);
  static const Duration movieDetailsCacheTtl = Duration(minutes: 30);
  static const Duration tvShowDetailsCacheTtl = Duration(minutes: 30);

  static const int episodeOverviewMaxLines = 3;
  static const int heroTitleMaxLines = 3;
  static const int heroTaglineMaxLines = 2;
  static const int primaryActionFlex = 4;
  static const int secondaryActionFlex = 1;
  static const double tabletBreakpoint = 600;
  static const double seasonsThreeColumnMinWidth = 480;
  static const double minRating = 0.0;
  static const double maxRating = 10.0;
  static const List<double> heroBackdropGradientStops = [0.0, 0.38, 0.86, 1.0];
  static const List<double> shimmerBackdropGradientStops = [0.0, 0.72, 1.0];
  static const int movieDetailsMemoryCacheMaxEntries = 30;
  static const int tvShowDetailsMemoryCacheMaxEntries = 30;
  static const int searchShimmerCount = 4;
  static const int searchMinReleaseYear = 1900;
  static const int searchMaxFutureYearOffset = 5;
  static const double searchPaginationScrollThreshold = 240;
  static const double homeMoviesPaginationScrollThreshold = 200;
  static const double homeTvShowsPaginationScrollThreshold = 160;
  static const int tvShowsShimmerCount = 6;
  static const double tvShowsPaginationScrollThreshold = 240;

  static const String detailsSectionChips = 'chips';
  static const String detailsSectionStats = 'stats';
  static const String detailsSectionOverview = 'overview';
  static const String detailsSectionSeasons = 'seasons';
  static const String detailsSectionAttribution = 'attribution';
  static const String detailsSectionActions = 'actions';

  static const String prefsKeyThemeMode = "PREFS_KEY_THEME_MODE";
  static const String prefsKeyCleanupPending = 'AUTH_CLEANUP_PENDING';
  static const String prefsKeyLang = "PREFS_KEY_LANG";
  static const String prefsKeyMovieGenres = "PREFS_KEY_MOVIE_GENRES";
  static const String prefsKeyTvGenres = "PREFS_KEY_TV_GENRES";
  static const String prefsKeyFavoriteMovieIds = "PREFS_KEY_FAVORITE_MOVIE_IDS";
  static const String prefsKeyFavoriteTvShowIds =
      "PREFS_KEY_FAVORITE_TV_SHOW_IDS";
  static const String prefsKeyMovieDetailsPrefix = "PREFS_KEY_MOVIE_DETAILS_";
  static const String prefsKeyMovieDetailsTimestampSuffix = "_CACHED_AT";
  static const String prefsKeyTvShowDetailsPrefix =
      "PREFS_KEY_TV_SHOW_DETAILS_";
  static const String prefsKeyTvShowDetailsTimestampSuffix = "_CACHED_AT";
  static const String accessTokenKey = 'access_token';
  static const String tmdbSessionIdKey = 'tmdb_session_id';
  static const String pendingRequestTokenKey = 'tmdb_pending_request_token';
  static const String pendingRequestTokenExpiresAtKey =
      'tmdb_pending_request_token_expires_at';
  static const String authCallbackScheme = 'prandana';
  static const String authCallbackHost = 'auth';
  static const String authCallbackPath = '/callback';
  static const String authCallbackUrl =
      '$authCallbackScheme://$authCallbackHost$authCallbackPath';
  static const String hiveBoxFavorites = 'favorites_media_box';
  static const String prefsKeyFavoritesOwner = 'PREFS_KEY_FAVORITES_OWNER';
  static const String favoritesOwnerGuest = 'guest';
  static const String favoritesOwnerAccountPrefix = 'account_';
  static String favoritesOwnerForAccount(int accountId) =>
      '$favoritesOwnerAccountPrefix$accountId';
  static const int favoritesHydrationConcurrency = 4;
  static const int favoritesSyncMaxPages = 10;
  static const int favoritesShimmerCount = 3;
  static const int watchlistShimmerCount = 3;
  static const double watchlistPaginationScrollThreshold = 240;
}
