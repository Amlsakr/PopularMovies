import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

import '../../domain/entities/movie_category.dart';
import '../mappers/movie_category_path.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';

abstract interface class HomeRemoteDataSource {
  Future<PaginatedResponseModel<MovieModel>> getMovies({
    required MovieCategory category,
    int page = 1,
  });

  Future<PaginatedResponseModel<TvShowModel>> getPopularTvShows({int page = 1});
}

@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<PaginatedResponseModel<MovieModel>> getMovies({
    required MovieCategory category,
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      category.path,
      queryParameters: {
        ApiConstants.queryLanguage: _appPreferences.getAppLanguage(),
        ApiConstants.queryPage: page,
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadMovies,
    );

    return PaginatedResponseModel<MovieModel>.fromJson(
      data,
      (json) => MovieModel.fromJson(json! as Map<String, dynamic>),
    );
  }

  @override
  Future<PaginatedResponseModel<TvShowModel>> getPopularTvShows({
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.popularTvShows,
      queryParameters: {
        ApiConstants.queryLanguage: _appPreferences.getAppLanguage(),
        ApiConstants.queryPage: page,
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadTvShows,
    );

    return PaginatedResponseModel<TvShowModel>.fromJson(
      data,
      (json) => TvShowModel.fromJson(json! as Map<String, dynamic>),
    );
  }
}
