import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/json_timestamp_cache.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tv_show_details_model.dart';

abstract interface class TvShowDetailsLocalDataSource {
  String get language;
  TvShowDetailsModel? getCachedTvShowDetails(int tvId);
  DateTime? getCachedTvShowDetailsTimestamp(int tvId);
  Future<void> cacheTvShowDetails(
    int tvId,
    TvShowDetailsModel details, {
    DateTime? cachedAt,
  });
  Set<int> getFavoriteTvShowIds();
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds);
  Set<int> getWatchlistTvShowIds();
  Future<void> saveWatchlistTvShowIds(Set<int> tvShowIds);
}

@LazySingleton(as: TvShowDetailsLocalDataSource)
class TvShowDetailsLocalDataSourceImpl implements TvShowDetailsLocalDataSource {
  TvShowDetailsLocalDataSourceImpl(this._prefs);
  @override
  String get language => AppPreferences(_prefs).getAppLanguage();
  JsonTimestampCache<TvShowDetailsModel> get _cache =>
      JsonTimestampCache<TvShowDetailsModel>(
        prefs: _prefs,
        keyPrefix: '${AppConstants.prefsKeyTvShowDetailsPrefix}${language}_',
        timestampSuffix: AppConstants.prefsKeyTvShowDetailsTimestampSuffix,
        fromJson: TvShowDetailsModel.fromJson,
        toJson: (value) => value.toJson(),
      );

  final SharedPreferences _prefs;

  @override
  TvShowDetailsModel? getCachedTvShowDetails(int tvId) => _cache.read(tvId);

  @override
  DateTime? getCachedTvShowDetailsTimestamp(int tvId) =>
      _cache.readTimestamp(tvId);

  @override
  Future<void> cacheTvShowDetails(
    int tvId,
    TvShowDetailsModel details, {
    DateTime? cachedAt,
  }) => _cache.write(tvId, details, cachedAt: cachedAt);

  @override
  Set<int> getFavoriteTvShowIds() =>
      AppPreferences.readFavoriteTvShowIds(_prefs);

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      AppPreferences.writeFavoriteTvShowIds(_prefs, tvShowIds);

  @override
  Set<int> getWatchlistTvShowIds() =>
      AppPreferences.readWatchlistTvShowIds(_prefs);

  @override
  Future<void> saveWatchlistTvShowIds(Set<int> tvShowIds) =>
      AppPreferences.writeWatchlistTvShowIds(_prefs, tvShowIds);
}
