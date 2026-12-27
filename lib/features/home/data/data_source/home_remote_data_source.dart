import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/tmdb_paginated_request.dart';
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
  }) => fetchTmdbPaginated<MovieModel>(
    dio: _dio,
    appPreferences: _appPreferences,
    path: category.path,
    page: page,
    emptyResponseMessage: AppString.failedToLoadMovies,
    fromJson: MovieModel.fromJson,
  );

  @override
  Future<PaginatedResponseModel<TvShowModel>> getPopularTvShows({
    int page = 1,
  }) => fetchTmdbPaginated<TvShowModel>(
    dio: _dio,
    appPreferences: _appPreferences,
    path: ApiConstants.popularTvShows,
    page: page,
    emptyResponseMessage: AppString.failedToLoadTvShows,
    fromJson: TvShowModel.fromJson,
  );
}
