abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String movieDetails = '/movie/:movieId';

  static String movieDetailsPath(int movieId) => '/movie/$movieId';
}
