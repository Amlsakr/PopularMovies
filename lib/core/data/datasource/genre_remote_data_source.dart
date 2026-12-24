import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';

abstract interface class GenreRemoteDataSource {
  Future<List<GenreModel>> getGenres(MediaType mediaType);
}

@LazySingleton(as: GenreRemoteDataSource)
class GenreRemoteDataSourceImpl implements GenreRemoteDataSource {
  const GenreRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<GenreModel>> getGenres(MediaType mediaType) async {
    final path = switch (mediaType) {
      MediaType.movie => ApiConstants.movieGenres,
      MediaType.tv => ApiConstants.tvGenres,
    };

    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.genresLanguage,
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: 'Empty response received for genres',
    );
    return GenreListResponse.fromJson(data).genres;
  }
}
