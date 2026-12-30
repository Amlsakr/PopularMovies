import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

abstract interface class WatchlistRemoteDataSource {
  Future<void> setWatchlist({
    required int accountId,
    required String sessionId,
    required MediaType mediaType,
    required int mediaId,
    required bool watchlist,
  });

  Future<PaginatedResponseModel<MovieModel>> getWatchlistMovies({
    required int accountId,
    required String sessionId,
    int page = 1,
  });

  Future<PaginatedResponseModel<TvShowModel>> getWatchlistTvShows({
    required int accountId,
    required String sessionId,
    int page = 1,
  });
}

@LazySingleton(as: WatchlistRemoteDataSource)
class WatchlistRemoteDataSourceImpl implements WatchlistRemoteDataSource {
  const WatchlistRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<void> setWatchlist({
    required int accountId,
    required String sessionId,
    required MediaType mediaType,
    required int mediaId,
    required bool watchlist,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      ApiConstants.accountWatchlist(accountId),
      queryParameters: {ApiConstants.querySessionId: sessionId},
      data: {
        'media_type': mediaType.name,
        'media_id': mediaId,
        'watchlist': watchlist,
      },
    );
  }

  @override
  Future<PaginatedResponseModel<MovieModel>> getWatchlistMovies({
    required int accountId,
    required String sessionId,
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.accountWatchlistMovies(accountId),
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
          _appPreferences.getAppLanguage(),
        ),
        ApiConstants.queryPage: page,
        ApiConstants.querySortBy: ApiConstants.watchlistSortCreatedAtDesc,
        ApiConstants.querySessionId: sessionId,
      },
    );
    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadWatchlist,
    );
    return PaginatedResponseModel<MovieModel>.fromJson(
      data,
      (json) => MovieModel.fromJson(json! as Map<String, dynamic>),
    );
  }

  @override
  Future<PaginatedResponseModel<TvShowModel>> getWatchlistTvShows({
    required int accountId,
    required String sessionId,
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.accountWatchlistTv(accountId),
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
          _appPreferences.getAppLanguage(),
        ),
        ApiConstants.queryPage: page,
        ApiConstants.querySortBy: ApiConstants.watchlistSortCreatedAtDesc,
        ApiConstants.querySessionId: sessionId,
      },
    );
    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadWatchlist,
    );
    return PaginatedResponseModel<TvShowModel>.fromJson(
      data,
      (json) => TvShowModel.fromJson(json! as Map<String, dynamic>),
    );
  }
}
