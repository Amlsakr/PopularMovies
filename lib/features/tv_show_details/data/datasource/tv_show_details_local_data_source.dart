import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/datasource/media_details_local_data_source_base.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';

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
  Future<void> saveFavoriteTvShow(FavoriteMediaModel item);
  FavoriteMediaModel? getFavoriteTvShow(int tvId);
  Future<void> removeFavoriteTvShow(int tvId);
}

@LazySingleton(as: TvShowDetailsLocalDataSource)
class TvShowDetailsLocalDataSourceImpl
    extends MediaDetailsLocalDataSourceBase<TvShowDetailsModel>
    implements TvShowDetailsLocalDataSource {
  TvShowDetailsLocalDataSourceImpl(
    super.prefs,
    super.favoritesLocalDataSource,
  ) : super(
        mediaType: MediaType.tv,
        keyPrefix: AppConstants.prefsKeyTvShowDetailsPrefix,
        timestampSuffix: AppConstants.prefsKeyTvShowDetailsTimestampSuffix,
        fromJson: TvShowDetailsModel.fromJson,
        toJson: (value) => value.toJson(),
      );

  @override
  TvShowDetailsModel? getCachedTvShowDetails(int tvId) =>
      getCachedDetails(tvId);

  @override
  DateTime? getCachedTvShowDetailsTimestamp(int tvId) =>
      getCachedDetailsTimestamp(tvId);

  @override
  Future<void> cacheTvShowDetails(
    int tvId,
    TvShowDetailsModel details, {
    DateTime? cachedAt,
  }) => cacheDetails(tvId, details, cachedAt: cachedAt);

  @override
  Set<int> getFavoriteTvShowIds() => getFavoriteIds();

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      saveFavoriteIds(tvShowIds);

  @override
  Future<void> saveFavoriteTvShow(FavoriteMediaModel item) =>
      saveFavorite(item);

  @override
  FavoriteMediaModel? getFavoriteTvShow(int tvId) => getFavorite(tvId);

  @override
  Future<void> removeFavoriteTvShow(int tvId) => removeFavorite(tvId);
}
