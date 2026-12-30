import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/network/tmdb_paginated_request.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../domain/entities/tv_show_category.dart';
import '../mappers/tv_show_category_path.dart';

abstract interface class TvShowsRemoteDataSource {
  Future<PaginatedResponseModel<TvShowModel>> getTvShows({
    required TvShowCategory category,
    int page = 1,
  });
}

@LazySingleton(as: TvShowsRemoteDataSource)
class TvShowsRemoteDataSourceImpl implements TvShowsRemoteDataSource {
  const TvShowsRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<PaginatedResponseModel<TvShowModel>> getTvShows({
    required TvShowCategory category,
    int page = 1,
  }) => fetchTmdbPaginated<TvShowModel>(
    dio: _dio,
    appPreferences: _appPreferences,
    path: category.path,
    page: page,
    emptyResponseMessage: AppString.failedToLoadTvShows,
    fromJson: TvShowModel.fromJson,
  );
}
