import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';

import '../../../../core/storage/app_preference.dart';

abstract interface class SearchRemoteDataSource {
  Future<PaginatedResponseModel<MovieModel>> searchMovies({
    required String query,
    int? year,
    int page = 1,
  });

  Future<PaginatedResponseModel<TvShowModel>> searchTvShows({
    required String query,
    int? year,
    int page = 1,
  });
}

@LazySingleton(as: SearchRemoteDataSource)
class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  const SearchRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<PaginatedResponseModel<MovieModel>> searchMovies({
    required String query,
    int? year,
    int page = 1,
  }) => _fetchPaginated(
    searchPath: ApiConstants.searchMovies,
    discoverPath: ApiConstants.discoverMovies,
    yearParamKey: ApiConstants.queryPrimaryReleaseYear,
    query: query,
    year: year,
    page: page,
    emptyErrorMessage: AppString.failedToLoadSearchResults,
    fromJson: MovieModel.fromJson,
  );

  @override
  Future<PaginatedResponseModel<TvShowModel>> searchTvShows({
    required String query,
    int? year,
    int page = 1,
  }) => _fetchPaginated(
    searchPath: ApiConstants.searchTvShows,
    discoverPath: ApiConstants.discoverTvShows,
    yearParamKey: ApiConstants.queryFirstAirDateYear,
    query: query,
    year: year,
    page: page,
    emptyErrorMessage: AppString.failedToLoadSearchResults,
    fromJson: TvShowModel.fromJson,
  );

  Future<PaginatedResponseModel<T>> _fetchPaginated<T>({
    required String searchPath,
    required String discoverPath,
    required String yearParamKey,
    required String query,
    required int? year,
    required int page,
    required String emptyErrorMessage,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    final trimmedQuery = query.trim();
    final isKeywordSearch = trimmedQuery.isNotEmpty;

    final queryParams = <String, dynamic>{
      ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
        _appPreferences.getAppLanguage(),
      ),
      ApiConstants.queryPage: page,
      ApiConstants.queryIncludeAdult: false,
      if (isKeywordSearch)
        ApiConstants.queryQuery: trimmedQuery
      else
        ApiConstants.querySortBy: ApiConstants.defaultDiscoverSort,
      if (year != null) yearParamKey: year,
    };

    final response = await _dio.get<Map<String, dynamic>>(
      isKeywordSearch ? searchPath : discoverPath,
      queryParameters: queryParams,
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: emptyErrorMessage,
    );

    return PaginatedResponseModel<T>.fromJson(
      data,
      (json) => fromJson(json! as Map<String, dynamic>),
    );
  }
}
