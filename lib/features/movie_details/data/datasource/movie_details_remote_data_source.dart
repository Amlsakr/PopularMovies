import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../../../core/storage/app_preference.dart';
import '../models/movie_details_model.dart';

abstract interface class MovieDetailsRemoteDataSource {
  Future<MovieDetailsModel> getMovieDetails(int movieId);
}

@LazySingleton(as: MovieDetailsRemoteDataSource)
class MovieDetailsRemoteDataSourceImpl implements MovieDetailsRemoteDataSource {
  const MovieDetailsRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.movieDetails(movieId),
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
          _appPreferences.getAppLanguage(),
        ),
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadMovieDetails,
    );

    return MovieDetailsModel.fromJson(data);
  }
}
