import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';

import '../../router/app_router.dart';
import '../../router/app_routes.dart';
import '../../storage/secure_storage.dart';
import '../api_constants.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorage _secureStorage;
  AuthInterceptor(this._secureStorage);
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final storedToken = await _secureStorage.readAccessToken();
    final token = ApiConstants.accessToken.isNotEmpty
        ? ApiConstants.accessToken
        : storedToken;
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConstants.headerAuthorization] =
          '${ApiConstants.headerBearer} $token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _secureStorage.clearAccessToken();

      final context = rootNavigatorKey.currentContext;
      if (context != null && context.mounted) {
        GoRouter.of(context).goNamed(AppRoutes.welcome);
      }
    }
    handler.next(err);
  }
}
