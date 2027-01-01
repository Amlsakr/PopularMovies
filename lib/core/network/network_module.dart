import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../storage/app_preference.dart';
import '../storage/secure_storage.dart';
import '../storage/user_scoped_data_cleaner.dart';
import 'api_constants.dart';
import 'auth_session_notifier.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  InternetConnection get internetConnection => InternetConnection();

  @lazySingleton
  Dio dio(
    SecureStorage secureStorage,
    AuthSessionNotifier sessionNotifier,
    AppPreferences appPreferences,
    UserScopedDataCleaner userScopedDataCleaner,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          ApiConstants.headerContentType: ApiConstants.applicationJson,
          ApiConstants.headerAccept: ApiConstants.applicationJson,
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(
        secureStorage,
        sessionNotifier,
        appPreferences,
        userScopedDataCleaner,
      ),
      ErrorMappingInterceptor(),
      if (kDebugMode) _SanitizedLogInterceptor(),
    ]);

    return dio;
  }
}

class _SanitizedLogInterceptor extends Interceptor {
  static final RegExp _accountIdPathPattern = RegExp(r'/account/\d+/');

  String _redactPath(String path) =>
      path.replaceAll(_accountIdPathPattern, '/account/<redacted>/');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('[HTTP] --> ${options.method} ${_redactPath(options.uri.path)}');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    debugPrint(
      '[HTTP] <-- ${response.statusCode} '
      '${_redactPath(response.requestOptions.uri.path)}',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '[HTTP] <-- ERROR ${err.response?.statusCode ?? err.type.name} '
      '${_redactPath(err.requestOptions.uri.path)}',
    );
    super.onError(err, handler);
  }
}
