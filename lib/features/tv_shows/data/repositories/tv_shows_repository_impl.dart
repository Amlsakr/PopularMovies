import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/mappers/paginated_response_mapper.dart';
import 'package:popular_movies/core/data/mappers/tv_show_mapper.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/entities/tv_show_category.dart';
import '../../domain/repositories/tv_shows_repository.dart';
import '../datasource/tv_shows_local_data_source.dart';
import '../datasource/tv_shows_remote_data_source.dart';

@LazySingleton(as: TvShowsRepository)
class TvShowsRepositoryImpl implements TvShowsRepository {
  TvShowsRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  final TvShowsRemoteDataSource _remoteDataSource;
  final TvShowsLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Result<PaginatedResult<TvShow>>> getTvShows({
    required TvShowCategory category,
    int page = 1,
  }) {
    final safePage = normalizePage(page);
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final response = await _remoteDataSource.getTvShows(
          category: category,
          page: safePage,
        );
        return response.toEntity((model) => model.toEntity());
      },
    );
  }

  @override
  Set<int> getFavoriteTvShowIds() => _localDataSource.getFavoriteTvShowIds();

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      _localDataSource.saveFavoriteTvShowIds(tvShowIds);
}
