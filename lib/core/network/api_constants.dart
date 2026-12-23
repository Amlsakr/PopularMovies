abstract final class ApiConstants {
  static const String baseUrl = "https://api.themoviedb.org/3/";
  static const String imageBaseUrl = "https://image.tmdb.org/t/p/w500";
  static const String accessToken = String.fromEnvironment("TMDB_ACCESS_TOKEN");
  static const String popularMovies = "movie/popular";
  static const String topRatedMovies = "movie/top_rated";
  static const String upcomingMovies = "movie/upcoming";
  static const String nowPlayingMovies = "movie/now_playing";
  static const String movieGenres = "genre/movie/list";
  static const String popularTvShows = "tv/popular";

  static String movieDetails(int movieId) => 'movie/$movieId';
  static String tvShowDetails(int tvId) => 'tv/$tvId';

  static const String queryLanguage = 'language';
  static const String queryPage = 'page';
  static const String defaultLanguage = 'en-US';
  static const String genresLanguage = 'en';

  static const String headerContentType = 'Content-Type';
  static const String headerAccept = 'Accept';
  static const String headerAuthorization = 'Authorization';
  static const String headerBearer = 'Bearer';
  static const String applicationJson = 'application/json';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
