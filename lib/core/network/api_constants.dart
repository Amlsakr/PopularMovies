abstract final class ApiConstants {
  static const String baseUrl = "https://api.themoviedb.org/3/";
  static const String imageBaseUrl = "https://image.tmdb.org/t/p/w500";
  static const String accessToken = String.fromEnvironment("TMDB_ACCESS_TOKEN");
  static const String popularMovies = "movie/popular";
  static const String topRatedMovies = "movie/top_rated";
  static const String upcomingMovies = "movie/upcoming";
  static const String nowPlayingMovies = "movie/now_playing";
  static const String movieGenres = "genre/movie/list";
  static const String tvGenres = "genre/tv/list";
  static const String popularTvShows = "tv/popular";
  static const String airingTodayTvShows = "tv/airing_today";
  static const String onTheAirTvShows = "tv/on_the_air";
  static const String topRatedTvShows = "tv/top_rated";
  static const String searchMovies = "search/movie";
  static const String searchTvShows = "search/tv";
  static const String discoverMovies = "discover/movie";
  static const String discoverTvShows = "discover/tv";
  static const String requestToken = "authentication/token/new";
  static const String session = "authentication/session/new";
  static const String deleteSession = "authentication/session";
  static const String account = "account";
  static const String tmdbAuthenticateBaseUrl =
      'https://www.themoviedb.org/authenticate/';
  static const String tmdbSignUpUrl = 'https://www.themoviedb.org/signup';

  static Uri tmdbAuthenticateUri(String requestToken, String redirectTo) =>
      Uri.parse(
        '$tmdbAuthenticateBaseUrl$requestToken',
      ).replace(queryParameters: {'redirect_to': redirectTo});

  static String movieDetails(int movieId) => 'movie/$movieId';
  static String tvShowDetails(int tvId) => 'tv/$tvId';
  static String accountFavorite(int accountId) => 'account/$accountId/favorite';
  static String accountFavoriteMovies(int accountId) =>
      'account/$accountId/favorite/movies';
  static String accountFavoriteTv(int accountId) =>
      'account/$accountId/favorite/tv';
  static String accountWatchlist(int accountId) =>
      'account/$accountId/watchlist';
  static String accountWatchlistMovies(int accountId) =>
      'account/$accountId/watchlist/movies';
  static String accountWatchlistTv(int accountId) =>
      'account/$accountId/watchlist/tv';

  static const String queryLanguage = 'language';
  static const String queryPage = 'page';
  static const String querySessionId = 'session_id';
  static const String queryQuery = 'query';
  static const String queryIncludeAdult = 'include_adult';
  static const String queryPrimaryReleaseYear = 'primary_release_year';
  static const String queryFirstAirDateYear = 'first_air_date_year';
  static const String querySortBy = 'sort_by';
  static const String defaultDiscoverSort = 'popularity.desc';
  static const String watchlistSortCreatedAtAsc = 'created_at.asc';
  static const String defaultLanguage = 'en-US';
  static const String genresLanguage = 'en';

  static String tmdbLanguageForCode(String code) => switch (code) {
    'ar' => 'ar-SA',
    'en' => 'en-US',
    _ => defaultLanguage,
  };

  static const String headerContentType = 'Content-Type';
  static const String headerAccept = 'Accept';
  static const String headerAuthorization = 'Authorization';
  static const String headerBearer = 'Bearer';
  static const String applicationJson = 'application/json';
  static const String requestTokenKey = 'request_token';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration logoutTimeout = Duration(seconds: 4);
}
