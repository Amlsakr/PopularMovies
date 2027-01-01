import 'package:dio/dio.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

Future<PaginatedResponseModel<T>> fetchTmdbPaginated<T>({
  required Dio dio,
  required AppPreferences appPreferences,
  required String path,
  required int page,
  required String emptyResponseMessage,
  required T Function(Map<String, dynamic> json) fromJson,
}) async {
  final response = await dio.get<Map<String, dynamic>>(
    path,
    queryParameters: {
      ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
        appPreferences.getAppLanguage(),
      ),
      ApiConstants.queryPage: page,
    },
  );

  final data = requireResponseData(
    response,
    emptyResponseMessage: emptyResponseMessage,
  );

  return PaginatedResponseModel<T>.fromJson(
    data,
    (json) => fromJson(json! as Map<String, dynamic>),
  );
}
