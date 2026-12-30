import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/response_data.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../models/request_token_model.dart';
import '../models/session_model.dart';
import '../models/tmdb_account_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<RequestTokenModel> createRequestToken();

  Future<SessionModel> createSession(String requestToken);

  Future<TmdbAccountModel> getAccountDetails(String sessionId);

  Future<void> deleteSession(String sessionId);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<RequestTokenModel> createRequestToken() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.requestToken,
    );
    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.authInvalidSession,
    );
    return RequestTokenModel.fromJson(data);
  }

  @override
  Future<SessionModel> createSession(String requestToken) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.session,
      data: {ApiConstants.requestTokenKey: requestToken},
    );
    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.authInvalidSession,
    );
    return SessionModel.fromJson(data);
  }

  @override
  Future<TmdbAccountModel> getAccountDetails(String sessionId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.account,
      queryParameters: {ApiConstants.querySessionId: sessionId},
    );
    final data = requireResponseData(
      response,
      emptyResponseMessage: AppString.authInvalidSession,
    );
    return TmdbAccountModel.fromJson(data);
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await _dio.delete<Map<String, dynamic>>(
      ApiConstants.deleteSession,
      data: {ApiConstants.querySessionId: sessionId},
      options: Options(
        sendTimeout: ApiConstants.logoutTimeout,
        receiveTimeout: ApiConstants.logoutTimeout,
      ),
    );
  }
}
