import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

abstract interface class GenreRemoteDataSource {
  Future<List<GenreModel>> getGenres(MediaType mediaType);
}

@LazySingleton(as: GenreRemoteDataSource)
class GenreRemoteDataSourceImpl implements GenreRemoteDataSource {
  const GenreRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<List<GenreModel>> getGenres(MediaType mediaType) async {
    final path = switch (mediaType) {
      MediaType.movie => ApiConstants.movieGenres,
      MediaType.tv => ApiConstants.tvGenres,
    };
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
          _appPreferences.getAppLanguage(),
        ),
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadGenres,
    );
    return GenreListResponse.fromJson(data).genres;
  }
}
