final class AppConstants {
  static const double elevation2 = 2;
  static const double elevation8 = 8;
  static const double glassBlurSigma = 10;
  static const double cardBorderOpacity = 0.5;

  static const Duration entranceStep = Duration(milliseconds: 90);
  static const Duration routeTransitionDuration = Duration(milliseconds: 500);
  static const Duration pressScaleDuration = Duration(milliseconds: 120);
  static const Duration stateTransitionDuration = Duration(milliseconds: 150);
  static const Duration iconSwitchDuration = Duration(milliseconds: 180);
  static const Duration shimmerDuration = Duration(milliseconds: 1200);
  static const Duration shareFeedbackDuration = Duration(milliseconds: 1500);
  static const Duration movieDetailsCacheTtl = Duration(minutes: 30);

  static const int movieDetailsMemoryCacheMaxEntries = 30;

  static const String prefsKeyThemeMode = "PREFS_KEY_THEME_MODE";
  static const String prefsKeyMovieGenres = "PREFS_KEY_MOVIE_GENRES";
  static const String prefsKeyFavoriteMovieIds = "PREFS_KEY_FAVORITE_MOVIE_IDS";
  static const String prefsKeyMovieDetailsPrefix = "PREFS_KEY_MOVIE_DETAILS_";
  static const String prefsKeyMovieDetailsTimestampSuffix = "_CACHED_AT";
  static const String accessTokenKey = 'access_token';
}
