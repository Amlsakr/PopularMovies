import 'package:dio/dio.dart';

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
        return const UnknownFailure();
    }
  }

  Failure _mapBadResponse() {
    final statusCode = response?.statusCode ?? 500;
    if (statusCode == 401 || statusCode == 403) return const AuthFailure();
    return const ServerFailure();
  }
}
