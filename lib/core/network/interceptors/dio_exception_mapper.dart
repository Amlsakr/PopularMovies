import 'package:dio/dio.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../error/failure.dart';

extension DioExceptionMapper on DioException {
  Failure toFailure() {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();

      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure();

      case DioExceptionType.badResponse:
        return _mapBadResponse();

      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return UnknownFailure(message ?? AppString.unknownError);
    }
  }

  Failure _mapBadResponse() {
    final statusCode = response?.statusCode ?? 500;
    final serverMessage = extractErrorMessage(response?.data);

    if (statusCode == 401 || statusCode == 403) {
      return AuthFailure(serverMessage ?? AppString.authFailed);
    }
    return ServerFailure(serverMessage ?? AppString.serverError);
  }

  String? extractErrorMessage(dynamic responseBody) {
    if (responseBody is Map<String, dynamic>) {
      final message =
          responseBody['status_message'] ??
          responseBody['message'] ??
          responseBody['error'];
      if (message is String && message.isNotEmpty) return message;
    }
    return null;
  }
}
