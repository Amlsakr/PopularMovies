import 'package:dio/dio.dart';

import '../../storage/app_preference.dart';
import '../../storage/secure_storage.dart';
import '../../storage/user_scoped_data_cleaner.dart';
import '../../utils/constants/app_constants.dart';
import '../api_constants.dart';
import '../auth_session_notifier.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorage _secureStorage;
  final AuthSessionNotifier _sessionNotifier;
  final AppPreferences? _appPreferences;
  final UserScopedDataCleaner? _userScopedDataCleaner;

  AuthInterceptor(
    this._secureStorage,
    this._sessionNotifier, [
    this._appPreferences,
    this._userScopedDataCleaner,
  ]);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = ApiConstants.accessToken.isNotEmpty
          ? ApiConstants.accessToken
          : await _secureStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers[ApiConstants.headerAuthorization] =
            '${ApiConstants.headerBearer} $token';
      }
    } catch (_) {
      // Proceed without Authorization header if secure storage read fails.
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    try {
      if (err.response?.statusCode == 401 &&
          _isUserSessionRequest(err.requestOptions)) {
        String? previousOwner;
        try {
          previousOwner = _appPreferences?.favoritesOwner;
        } catch (_) {}

        var cleanupFailed = false;
        try {
          await _secureStorage.clearSessionId();
        } catch (_) {
          cleanupFailed = true;
        }
        try {
          await _secureStorage.clearPendingRequestToken();
        } catch (_) {
          cleanupFailed = true;
        }
        if (previousOwner != null &&
            previousOwner.startsWith(AppConstants.favoritesOwnerAccountPrefix)) {
          try {
            await _userScopedDataCleaner?.clearOwner(previousOwner);
          } catch (_) {
            cleanupFailed = true;
          }
        }
        try {
          await _appPreferences?.clearUserScopedData();
        } catch (_) {
          cleanupFailed = true;
        }
        if (cleanupFailed) {
          try {
            await _appPreferences?.markCleanupPending(true);
          } catch (_) {}
        }
        _sessionNotifier.notifySessionExpired();
      }
    } finally {
      handler.next(err);
    }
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
