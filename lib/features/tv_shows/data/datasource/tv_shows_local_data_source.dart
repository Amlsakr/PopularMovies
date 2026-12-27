import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class TvShowsLocalDataSource {
  Set<int> getFavoriteTvShowIds();
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds);
}

@LazySingleton(as: TvShowsLocalDataSource)
class TvShowsLocalDataSourceImpl implements TvShowsLocalDataSource {
  const TvShowsLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Set<int> getFavoriteTvShowIds() => AppPreferences.readFavoriteTvShowIds(_prefs);

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      AppPreferences.writeFavoriteTvShowIds(_prefs, tvShowIds);
}
