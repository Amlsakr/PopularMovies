import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../models/movie_details_model.dart';

abstract interface class MovieDetailsRemoteDataSource {
  Future<MovieDetailsModel> getMovieDetails(int movieId);
}

@LazySingleton(as: MovieDetailsRemoteDataSource)
class MovieDetailsRemoteDataSourceImpl implements MovieDetailsRemoteDataSource {
  const MovieDetailsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.movieDetails(movieId),
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.defaultLanguage,
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadMovieDetails,
    );

    return MovieDetailsModel.fromJson(data);
  }
}
