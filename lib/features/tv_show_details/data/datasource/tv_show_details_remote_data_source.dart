import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../models/tv_show_details_model.dart';

abstract interface class TvShowDetailsRemoteDataSource {
  Future<TvShowDetailsModel> getTvShowDetails(int tvId);
}

@LazySingleton(as: TvShowDetailsRemoteDataSource)
class TvShowDetailsRemoteDataSourceImpl
    implements TvShowDetailsRemoteDataSource {
  const TvShowDetailsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<TvShowDetailsModel> getTvShowDetails(int tvId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.tvShowDetails(tvId),
      queryParameters: {
        ApiConstants.queryLanguage: ApiConstants.defaultLanguage,
      },
    );

    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.failedToLoadTvShowDetails,
    );

    return TvShowDetailsModel.fromJson(data);
  }
}
