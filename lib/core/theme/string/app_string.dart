abstract final class AppString {
  static const String appLogo = 'App logo';
  static const String byCreatingAccount =
      'By creating an account you get access to an unlimited number of movies';
  static const String brandName = 'PRANDANA';
  static const String signIn = 'Sign in';
  static const String signUp = 'Sign up';
  static const String facebookSignIn = 'Sign in with Facebook';
  static const String asGuest = 'As Guest';
  static const String facebookSignInComingSoon = 'Facebook sign-in coming soon';
  static const String authWaitingForTmdbApproval =
      'Waiting for TMDB authorization...';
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
  static const String authSignInWithTmdb = 'Sign in with TMDB';
  static const String authSignOut = 'Sign out';
  static const String authSignedInWithTmdb = 'Signed in with TMDB';
  static const String authBrowsingAsGuest = 'Browsing as Guest';
  static const String authGuestProfileHint =
      'Sign in with your TMDB account to connect your profile.';
  static const String authTmdbAccountTitle = 'TMDB Account';
  static const String authLoadingAccountDetails = 'Loading account details...';
  static const String pageNotFound = 'Page not found';
  static const String dismiss = 'Dismiss';

  // Home screen
  static const String moviesLabel = 'MOVIES';
  static const String whatWouldYouLikeToSee =
      'What would you like to see today?';
  static const String popular = 'Popular';
  static const String topRated = 'Top Rated';
  static const String nowPlaying = 'Now Playing';
  static const String genreAll = 'All';
  static const String genreDrama = 'Drama';
  static const String genreThriller = 'Thriller';
  static const String genreSciFi = 'Sci-Fi';
  static const String popularTvShows = 'Popular TV Shows';
  static const String seeAll = 'See all';
  static const String selectCategory = 'Select category';
  static const String searchMovies = 'Search movies and TV shows';
  static const String searchMoviesOrTvHint = 'Search movies or TV shows...';
  static const String seeAllTvShowsComingSoon = 'All TV shows coming soon';
  static const String noMoviesFound = 'No movies match your filter';
  static const String retry = 'Retry';
  static const String failedToLoadTvShows = 'Failed to load TV shows';
  static const String noTvShowsFound = 'No TV shows found';
  static const String navHome = 'Home';
  static const String navFavorites = 'Favorites';
  static const String navNotifications = 'Notifications';
  static const String navProfile = 'Profile';
  static const String noInternetConnection = 'No internet connection';
  static const String serverError = 'Server error occurred';
  static const String authFailed = 'Authentication failed';
  static const String connectionTimedOut = 'Connection timed out';
  static const String unknownError = 'An unexpected error occurred';

  // Movie Details screen
  static const String movieDetailsTitle = 'Movie Details';
  static const String backToMovies = 'Back to movies';
  static const String toggleFavorite = 'Toggle favorite';
  static const String lengthLabel = 'Length';
  static const String languageLabel = 'Language';
  static const String reviewsLabel = 'Reviews';
  static const String overviewHeading = 'Overview';
  static const String noOverviewAvailable =
      'No storyline available for this movie yet.';
  static const String collectionLabel = 'Collection';
  static const String productionLabel = 'Production';
  static const String visitHomepage = 'Visit Homepage';
  static const String shareMovie = 'Share movie';
  static const String linkCopiedToClipboard = 'Movie link copied to clipboard';
  static const String homepageUnavailable = 'Homepage not available';
  static const String adultBadge = '18+';
  static const String notAvailable = 'N/A';
  static const String hoursShort = 'h';
  static const String minutesShort = 'm';
  static const String compactThousandSuffix = 'k';
  static const String compactMillionSuffix = 'M';
  static const String middleDotSeparator = ' \u00B7 ';
  static const String shareSeparator = ' \u2014 ';
  static const String tmdbMovieWebPrefix = 'https://www.themoviedb.org/movie/';
  static const String failedToLoadMovieDetails = 'Failed to load movie details';

  // TV Show Details screen
  static const String tvShowDetailsTitle = 'TV Show Details';
  static const String backToTvShows = 'Back to TV shows';
  static const String seasonsLabel = 'Seasons';
  static const String episodesLabel = 'Episodes';
  static const String episodeRunLabel = 'Episode Run';
  static const String latestRunLabel = 'Latest Ep Run';
  static const String seasonsHeading = 'Seasons';
  static const String createdByLabel = 'Created by';
  static const String networksLabel = 'Networks';
  static const String addToWatchlist = 'Add to Watchlist';
  static const String inWatchlist = 'In Watchlist';
  static const String shareTvShow = 'Share TV show';
  static const String tvLinkCopiedToClipboard =
      'TV show link copied to clipboard';
  static const String noTvOverviewAvailable =
      'No storyline available for this TV show yet.';
  static const String failedToLoadTvShowDetails =
      'Failed to load TV show details';
  static const String tmdbTvWebPrefix = 'https://www.themoviedb.org/tv/';
  static const String reviewSingularSuffix = ' review';
  static const String reviewsPluralSuffix = ' reviews';
  static const String episodeSingularSuffix = ' episode';
  static const String episodesPluralSuffix = ' episodes';
  static const String finaleLabel = 'Finale';
  static const String seriesFinaleLabel = 'Series Finale';
  static const String seasonFinaleLabel = 'Season Finale';
  static const String latestEpisodeLabel = 'Latest Episode';
  static const String nextEpisodeLabel = 'Next Episode';
  static const String specialsLabel = 'Specials';
  static const String seasonFallbackPrefix = 'Season ';
  static const String seasonShortPrefix = 'S';
  static const String episodeShortPrefix = 'E';
  static const String spaceSeparator = ' ';
  static const String presentLabel = 'Present';
  static const String enDashSeparator = ' \u2013 ';
  static const String starPrefix = '\u2605 ';
  static const List<String> shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  // Search screen
  static const String searchTitle = 'Search';
  static const String backToHome = 'Back to home';
  static const String clearSearch = 'Clear search';
  static const String searchFiltersLabel = 'Search filters';
  static const String searchFilterMovies = 'Movies';
  static const String searchFilterTvShows = 'TV Shows';
  static const String searchBadgeMovie = 'Movie';
  static const String searchBadgeTvShow = 'TV Show';
  static const String anyYear = 'Any Year';
  static const String selectReleaseYear = 'Select Release Year';
  static const String resetFilters = 'Reset';
  static const String searchingLabel = 'Searching...';
  static const String resultSingularSuffix = ' result';
  static const String resultsPluralSuffix = ' results';
  static const String seasonSingularSuffix = ' Season';
  static const String seasonsPluralSuffix = ' Seasons';
  static const String noSearchResultsTitle = 'No matches found';
  static const String noSearchResultsSubtitle =
      'Try adjusting your search keywords, media type, or release year filter.';
  static const String failedToLoadSearchResults =
      'Failed to load search results';
  static const String favoritePrefix = 'Favorite ';
}
