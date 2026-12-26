import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/json_timestamp_cache.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/search_media_type.dart';

class CachedSearchItemMetadata {
  const CachedSearchItemMetadata({this.runtimeMinutes, this.seasonsCount});

  final int? runtimeMinutes;
  final int? seasonsCount;
}

abstract interface class SearchLocalDataSource {
  Set<int> getFavoriteIds(SearchMediaType mediaType);

  Future<void> saveFavoriteIds(SearchMediaType mediaType, Set<int> ids);

  CachedSearchItemMetadata? getCachedItemMetadata({
    required int id,
    required SearchMediaType mediaType,
  });
}

@LazySingleton(as: SearchLocalDataSource)
class SearchLocalDataSourceImpl implements SearchLocalDataSource {
  const SearchLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Set<int> getFavoriteIds(SearchMediaType mediaType) => switch (mediaType) {
    SearchMediaType.movie => AppPreferences.readFavoriteMovieIds(_prefs),
    SearchMediaType.tv => AppPreferences.readFavoriteTvShowIds(_prefs),
  };

  @override
  Future<void> saveFavoriteIds(
    SearchMediaType mediaType,
    Set<int> ids,
  ) => switch (mediaType) {
    SearchMediaType.movie => AppPreferences.writeFavoriteMovieIds(_prefs, ids),
    SearchMediaType.tv => AppPreferences.writeFavoriteTvShowIds(_prefs, ids),
  };

  @override
  CachedSearchItemMetadata? getCachedItemMetadata({
    required int id,
    required SearchMediaType mediaType,
  }) {
    if (id <= 0) return null;
    try {
      final language = AppPreferences(_prefs).getAppLanguage();
      final keyPrefix = switch (mediaType) {
        SearchMediaType.movie =>
          '${AppConstants.prefsKeyMovieDetailsPrefix}${language}_',
        SearchMediaType.tv =>
          '${AppConstants.prefsKeyTvShowDetailsPrefix}${language}_',
      };
      final decoded = JsonTimestampCache.readRawJson(
        _prefs,
        keyPrefix: keyPrefix,
        id: id,
      );
      if (decoded == null) return null;
      if (mediaType == SearchMediaType.movie) {
        final runtime = (decoded['runtime'] as num?)?.toInt();
        if (runtime != null && runtime > 0) {
          return CachedSearchItemMetadata(runtimeMinutes: runtime);
        }
        return null;
      }

      final runtimes = decoded['episode_run_time'];
      int? episodeRuntime;
      if (runtimes is List<dynamic>) {
        for (final entry in runtimes) {
          final parsed = (entry as num?)?.toInt();
          if (parsed != null && parsed > 0) {
            episodeRuntime = parsed;
            break;
          }
        }
      }
      final seasons = (decoded['number_of_seasons'] as num?)?.toInt();
      if (episodeRuntime == null && (seasons == null || seasons <= 0)) {
        return null;
      }
      return CachedSearchItemMetadata(
        runtimeMinutes: episodeRuntime,
        seasonsCount: seasons != null && seasons > 0 ? seasons : null,
      );
    } catch (_) {
      return null;
    }
  }
}
