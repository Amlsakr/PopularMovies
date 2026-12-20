import 'package:dio/dio.dart';

import 'dio_exception_mapper.dart';

class ErrorMappingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final customErr = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: err.toFailure(),
      stackTrace: err.stackTrace,
    );
    handler.next(customErr);
  }
}
