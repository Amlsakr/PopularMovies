import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tv_show_details_model.dart';

abstract interface class TvShowDetailsLocalDataSource {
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
  const TvShowDetailsLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  String _detailsKey(int tvId) =>
      '${AppConstants.prefsKeyTvShowDetailsPrefix}$tvId';

  String _timestampKey(int tvId) =>
      '${_detailsKey(tvId)}${AppConstants.prefsKeyTvShowDetailsTimestampSuffix}';

  @override
  TvShowDetailsModel? getCachedTvShowDetails(int tvId) {
    try {
      final raw = _prefs.getString(_detailsKey(tvId));
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return TvShowDetailsModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  DateTime? getCachedTvShowDetailsTimestamp(int tvId) {
    try {
      final millis = _prefs.getInt(_timestampKey(tvId));
      if (millis == null || millis <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheTvShowDetails(
    int tvId,
    TvShowDetailsModel details, {
    DateTime? cachedAt,
  }) async {
    final encoded = jsonEncode(details.toJson());
    final timestamp = (cachedAt ?? DateTime.now()).millisecondsSinceEpoch;
    await _prefs.setString(_detailsKey(tvId), encoded);
    await _prefs.setInt(_timestampKey(tvId), timestamp);
  }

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
