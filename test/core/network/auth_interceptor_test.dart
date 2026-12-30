import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/auth_session_notifier.dart';
import 'package:popular_movies/core/network/interceptors/auth_interceptor.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/core/storage/user_scoped_data_cleaner.dart';

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockAppPreferences extends Mock implements AppPreferences {}

class _MockUserScopedDataCleaner extends Mock
    implements UserScopedDataCleaner {}

class _FakeErrorInterceptorHandler extends Fake
    implements ErrorInterceptorHandler {
  DioException? forwardedError;

  @override
  void next(DioException err) {
    forwardedError = err;
  }
}

void main() {
  group('AuthInterceptor 401 session eviction', () {
    late _MockSecureStorage secureStorage;
    late _MockAppPreferences appPreferences;
    late _MockUserScopedDataCleaner cleaner;
    late AuthSessionNotifier sessionNotifier;
    late AuthInterceptor interceptor;

    setUp(() {
      secureStorage = _MockSecureStorage();
      appPreferences = _MockAppPreferences();
      cleaner = _MockUserScopedDataCleaner();
      sessionNotifier = AuthSessionNotifier();
      interceptor = AuthInterceptor(
        secureStorage,
        sessionNotifier,
        appPreferences,
        cleaner,
      );

      when(() => appPreferences.favoritesOwner).thenReturn('account_99');
      when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
      when(
        () => secureStorage.clearPendingRequestToken(),
      ).thenAnswer((_) async {});
      when(() => cleaner.clearOwner(any())).thenAnswer((_) async {});
      when(() => appPreferences.clearUserScopedData()).thenAnswer((_) async {});
      when(
        () => appPreferences.markCleanupPending(any()),
      ).thenAnswer((_) async {});
    });

    tearDown(() {
      sessionNotifier.dispose();
    });

    test(
      'clears tokens, owner favorites, user prefs, and notifies on 401 user-session request',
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
        verify(() => cleaner.clearOwner('account_99')).called(1);
        verify(() => appPreferences.clearUserScopedData()).called(1);
        expect(notified, isTrue);
        expect(handler.forwardedError, err);
      },
    );

    test(
      'still notifies and forwards error when clearSessionId throws',
      () async {
        when(
          () => secureStorage.clearSessionId(),
        ).thenThrow(StateError('Session removal failed'));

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

        verify(() => appPreferences.markCleanupPending(true)).called(1);
        expect(notified, isTrue);
        expect(handler.forwardedError, err);
      },
    );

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

    test('does not evict session on 401 for non-session request', () async {
      final requestOptions = RequestOptions(path: ApiConstants.popularMovies);
      final err = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final handler = _FakeErrorInterceptorHandler();

      interceptor.onError(err, handler);
      await Future<void>.delayed(Duration.zero);

      verifyNever(() => secureStorage.clearSessionId());
      verifyNever(() => cleaner.clearOwner(any()));
      verifyNever(() => appPreferences.clearUserScopedData());
    });
  });
}
