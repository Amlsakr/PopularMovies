import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/auth_session_notifier.dart';
import 'package:popular_movies/core/network/interceptors/auth_interceptor.dart';
import 'package:popular_movies/core/router/app_router.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockAppPreferences extends Mock implements AppPreferences {}

class _FakeErrorInterceptorHandler extends Fake
    implements ErrorInterceptorHandler {
  DioException? forwardedError;

  @override
  void next(DioException err) {
    forwardedError = err;
  }
}

void main() {
  group('routeBucketForStatus', () {
    test('groups unauthenticated and authorizing into welcome bucket', () {
      expect(routeBucketForStatus(AuthStatus.initial), AuthRouteBucket.splash);
      expect(
        routeBucketForStatus(AuthStatus.unauthenticated),
        AuthRouteBucket.welcome,
      );
      expect(
        routeBucketForStatus(AuthStatus.authorizing),
        AuthRouteBucket.welcome,
      );
      expect(
        routeBucketForStatus(AuthStatus.authenticated),
        AuthRouteBucket.app,
      );
      expect(routeBucketForStatus(AuthStatus.guest), AuthRouteBucket.app);
    });
  });

  group('AuthInterceptor 401 session eviction', () {
    late _MockSecureStorage secureStorage;
    late _MockAppPreferences appPreferences;
    late AuthSessionNotifier sessionNotifier;
    late AuthInterceptor interceptor;

    setUp(() {
      secureStorage = _MockSecureStorage();
      appPreferences = _MockAppPreferences();
      sessionNotifier = AuthSessionNotifier();
      interceptor = AuthInterceptor(
        secureStorage,
        sessionNotifier,
        appPreferences,
      );

      when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
      when(
        () => secureStorage.clearPendingRequestToken(),
      ).thenAnswer((_) async {});
      when(() => appPreferences.clearUserScopedData()).thenAnswer((_) async {});
    });

    tearDown(() {
      sessionNotifier.dispose();
    });

    test('clears tokens, user prefs, and notifies on 401 user-session request',
        () async {
      var notified = false;
      final sub = sessionNotifier.onSessionExpired.listen((_) {
        notified = true;
      });
      addTearDown(sub.cancel);

      final requestOptions = RequestOptions(
        path: ApiConstants.account,
        queryParameters: {ApiConstants.querySessionId: 'sess-99'},
      );
      final err = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final handler = _FakeErrorInterceptorHandler();

      interceptor.onError(err, handler);
      await Future<void>.delayed(Duration.zero);

      verify(() => secureStorage.clearSessionId()).called(1);
      verify(() => secureStorage.clearPendingRequestToken()).called(1);
      verify(() => appPreferences.clearUserScopedData()).called(1);
      expect(notified, isTrue);
      expect(handler.forwardedError, err);
    });

    test('does not evict session on 401 for deleteSession endpoint', () async {
      final requestOptions = RequestOptions(
        path: ApiConstants.deleteSession,
        data: {ApiConstants.querySessionId: 'sess-99'},
      );
      final err = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final handler = _FakeErrorInterceptorHandler();

      interceptor.onError(err, handler);
      await Future<void>.delayed(Duration.zero);

      verifyNever(() => secureStorage.clearSessionId());
      verifyNever(() => appPreferences.clearUserScopedData());
    });
  });
}
