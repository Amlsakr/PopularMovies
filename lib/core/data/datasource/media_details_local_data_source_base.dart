import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/json_timestamp_cache.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared local cache + favorites delegation for Movie and TV Show details.
abstract class MediaDetailsLocalDataSourceBase<TModel> {
  MediaDetailsLocalDataSourceBase(
    this._prefs,
    this._favoritesLocalDataSource, {
    required this.mediaType,
    required this.keyPrefix,
    required this.timestampSuffix,
    required this.fromJson,
    required this.toJson,
  });

  final SharedPreferences _prefs;
  final FavoritesLocalDataSource _favoritesLocalDataSource;
  final MediaType mediaType;
  final String keyPrefix;
  final String timestampSuffix;
  final TModel Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(TModel value) toJson;

  String get language => AppPreferences.readAppLanguage(_prefs);

  JsonTimestampCache<TModel> get _cache => JsonTimestampCache<TModel>(
    prefs: _prefs,
    keyPrefix: '$keyPrefix${language}_',
    timestampSuffix: timestampSuffix,
    fromJson: fromJson,
    toJson: toJson,
  );

  TModel? getCachedDetails(int id) => _cache.read(id);

  DateTime? getCachedDetailsTimestamp(int id) => _cache.readTimestamp(id);

  Future<void> cacheDetails(
    int id,
    TModel details, {
    DateTime? cachedAt,
  }) => _cache.write(id, details, cachedAt: cachedAt);

  Set<int> getFavoriteIds() => _favoritesLocalDataSource.getFavoriteIds(mediaType);

  Future<void> saveFavoriteIds(Set<int> ids) =>
      _favoritesLocalDataSource.syncFavoriteIds(mediaType, ids);

  Future<void> saveFavorite(FavoriteMediaModel item) =>
      _favoritesLocalDataSource.saveFavorite(item);

  FavoriteMediaModel? getFavorite(int id) =>
      _favoritesLocalDataSource.getFavorite(mediaType, id);

  Future<void> removeFavorite(int id) =>
      _favoritesLocalDataSource.removeFavorite(mediaType, id);
}
