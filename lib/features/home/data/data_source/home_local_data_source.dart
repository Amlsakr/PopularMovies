import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class HomeLocalDataSource {
  Set<int> getFavoriteMovieIds();
  Future<void> saveFavoriteMovieIds(Set<int> movieIds);
}

@LazySingleton(as: HomeLocalDataSource)
class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  const HomeLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Set<int> getFavoriteMovieIds() => AppPreferences.readFavoriteMovieIds(_prefs);

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      AppPreferences.writeFavoriteMovieIds(_prefs, movieIds);
}
