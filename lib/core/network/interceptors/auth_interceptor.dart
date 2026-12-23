import 'package:dio/dio.dart';

import '../../storage/app_preference.dart';
import '../../storage/secure_storage.dart';
import '../api_constants.dart';
import '../auth_session_notifier.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorage _secureStorage;
  final AuthSessionNotifier _sessionNotifier;
  final AppPreferences? _appPreferences;

  AuthInterceptor(
    this._secureStorage,
    this._sessionNotifier, [
    this._appPreferences,
  ]);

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
    if (err.response?.statusCode == 401 &&
        _isUserSessionRequest(err.requestOptions)) {
      await _secureStorage.clearSessionId();
      await _secureStorage.clearPendingRequestToken();
      try {
        await _appPreferences?.clearUserScopedData();
      } catch (_) {}
      _sessionNotifier.notifySessionExpired();
    }
    handler.next(err);
  }

  bool _isUserSessionRequest(RequestOptions options) {
    final normalizedPath = options.path.startsWith('/')
        ? options.path.substring(1)
        : options.path;
    if (normalizedPath == ApiConstants.deleteSession) {
      return false;
    }

    final querySession = options.queryParameters[ApiConstants.querySessionId];
    if (querySession is String && querySession.isNotEmpty) {
      return true;
    }

    final body = options.data;
    if (body is Map && body[ApiConstants.querySessionId] is String) {
      final bodySession = body[ApiConstants.querySessionId] as String;
      return bodySession.isNotEmpty;
    }

    return false;
  }
}
