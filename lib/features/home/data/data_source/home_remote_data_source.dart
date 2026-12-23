import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/api_constants.dart';

import '../../domain/entities/movie_category.dart';
import '../mappers/movie_category_path.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/paginated_response_model.dart';
import '../models/tv_show_model.dart';

abstract interface class HomeRemoteDataSource {
  Future<PaginatedResponseModel<MovieModel>> getMovies({
    required MovieCategory category,
    int page = 1,
  });

  Future<List<GenreModel>> getMovieGenres();

  Future<PaginatedResponseModel<TvShowModel>> getPopularTvShows({int page = 1});
}

@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PaginatedResponseModel<MovieModel>> getMovies({
    required MovieCategory category,
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      category.path,
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.defaultLanguage,
        ApiConstants.queryPage: page,
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ServerFailure('Empty response received for movies');
    }

    return PaginatedResponseModel<MovieModel>.fromJson(
      data,
      (json) => MovieModel.fromJson(json! as Map<String, dynamic>),
    );
  }

  @override
  Future<List<GenreModel>> getMovieGenres() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.movieGenres,
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.genresLanguage,
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ServerFailure('Empty response received for movie genres');
    }

    return GenreListResponse.fromJson(data).genres;
  }

  @override
  Future<PaginatedResponseModel<TvShowModel>> getPopularTvShows({
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.popularTvShows,
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.defaultLanguage,
        ApiConstants.queryPage: page,
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ServerFailure('Empty response received for TV shows');
    }

    return PaginatedResponseModel<TvShowModel>.fromJson(
      data,
      (json) => TvShowModel.fromJson(json! as Map<String, dynamic>),
    );
  }
}
