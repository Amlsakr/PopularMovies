import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../models/tv_show_details_model.dart';

abstract interface class TvShowDetailsRemoteDataSource {
  Future<TvShowDetailsModel> getTvShowDetails(int tvId);
}

@LazySingleton(as: TvShowDetailsRemoteDataSource)
class TvShowDetailsRemoteDataSourceImpl
    implements TvShowDetailsRemoteDataSource {
  const TvShowDetailsRemoteDataSourceImpl(this._dio, this._appPreferences);

  final Dio _dio;
  final AppPreferences _appPreferences;

  @override
  Future<TvShowDetailsModel> getTvShowDetails(int tvId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.tvShowDetails(tvId),
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.tmdbLanguageForCode(
          _appPreferences.getAppLanguage(),
        ),
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadTvShowDetails,
    );

    return TvShowDetailsModel.fromJson(data);
  }
}
