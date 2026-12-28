abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String favorites = '/favorites';
  static const String watchlist = '/watchlist';
  static const String search = '/search';
  static const String tvShows = '/tv-shows';
  static const String movieDetails = '/movie/:movieId';
  static const String tvShowDetails = '/tv/:tvId';

  static String movieDetailsPath(int movieId) => '/movie/$movieId';
  static String tvShowDetailsPath(int tvId) => '/tv/$tvId';
}
