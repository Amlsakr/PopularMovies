import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/auth_session_notifier.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/auth/data/auth_repository.dart';
import 'package:popular_movies/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:popular_movies/features/auth/data/models/request_token_model.dart';
import 'package:popular_movies/features/auth/data/models/session_model.dart';
import 'package:popular_movies/features/auth/data/models/tmdb_account_model.dart';
import 'package:popular_movies/features/auth/domain/entities/pending_request_token.dart';
import 'package:popular_movies/features/auth/domain/entities/tmdb_account.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class _MockAppPreferences extends Mock implements AppPreferences {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late _MockAuthRemoteDataSource remoteDataSource;
  late _MockSecureStorage secureStorage;
  late _MockAppPreferences appPreferences;
  late AuthSessionNotifier sessionNotifier;
  late _MockNetworkInfo networkInfo;
  late AuthRepositoryImpl repository;

  setUp(() {
    remoteDataSource = _MockAuthRemoteDataSource();
    secureStorage = _MockSecureStorage();
    appPreferences = _MockAppPreferences();
    when(() => appPreferences.cleanupPending).thenReturn(false);
    when(
      () => appPreferences.markCleanupPending(any()),
    ).thenAnswer((_) async {});
    sessionNotifier = AuthSessionNotifier();
    networkInfo = _MockNetworkInfo();
    when(() => appPreferences.setFavoritesOwner(any())).thenAnswer((_) async {});
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    repository = AuthRepositoryImpl(
      remoteDataSource,
      secureStorage,
      appPreferences,
      sessionNotifier,
      networkInfo,
    );
  });

  tearDown(() {
    sessionNotifier.dispose();
  });

  group('SecureStorage resilience & serialization', () {
    test(
      'self-heals and returns null when FlutterSecureStorage throws PlatformException',
      () async {
        final rawStorage = _MockFlutterSecureStorage();
        final guarded = SecureStorage(rawStorage);

        when(
          () => rawStorage.read(key: AppConstants.tmdbSessionIdKey),
        ).thenThrow(PlatformException(code: 'BadPaddingException'));
        when(
          () => rawStorage.delete(key: AppConstants.tmdbSessionIdKey),
        ).thenAnswer((_) async {});

        expect(await guarded.readSessionId(), isNull);
        verify(
          () => rawStorage.delete(key: AppConstants.tmdbSessionIdKey),
        ).called(1);
      },
    );

    test(
      'serializes concurrent clearPendingRequestToken and savePendingRequestToken',
      () async {
        final rawStorage = _MockFlutterSecureStorage();
        final guarded = SecureStorage(rawStorage);
        final events = <String>[];

        when(() => rawStorage.delete(key: any(named: 'key'))).thenAnswer((
          inv,
        ) async {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          events.add('delete:${inv.namedArguments[#key]}');
        });
        when(
          () => rawStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((inv) async {
          events.add('write:${inv.namedArguments[#key]}');
        });

        final clearFuture = guarded.clearPendingRequestToken();
        final saveFuture = guarded.savePendingRequestToken(
          token: 'new-token',
          expiresAt: '2099-01-01 00:00:00 UTC',
        );
        await Future.wait([clearFuture, saveFuture]);

        expect(events, [
          'delete:${AppConstants.pendingRequestTokenKey}',
          'delete:${AppConstants.pendingRequestTokenExpiresAtKey}',
          'write:${AppConstants.pendingRequestTokenKey}',
          'write:${AppConstants.pendingRequestTokenExpiresAtKey}',
        ]);
      },
    );
  });

  group('PendingRequestToken expiry validation', () {
    test('fails closed as expired when expiresAtRaw is empty or malformed', () {
      const emptyExpiry = PendingRequestToken(token: 'tok', expiresAtRaw: '');
      const malformedExpiry = PendingRequestToken(
        token: 'tok',
        expiresAtRaw: 'not-a-date',
      );

      expect(emptyExpiry.isExpired, isTrue);
      expect(malformedExpiry.isExpired, isTrue);
    });
  });

  group('isLoggedIn', () {
    test('returns true when a non-empty session id is stored', () async {
      when(
        () => secureStorage.readSessionId(),
      ).thenAnswer((_) async => 'session-123');

      expect(await repository.isLoggedIn(), isTrue);
    });

    test(
      'returns false when session id is null, empty, or storage throws',
      () async {
        when(() => secureStorage.readSessionId()).thenAnswer((_) async => null);
        expect(await repository.isLoggedIn(), isFalse);

        when(() => secureStorage.readSessionId()).thenAnswer((_) async => '');
        expect(await repository.isLoggedIn(), isFalse);

        when(
          () => secureStorage.readSessionId(),
        ).thenThrow(Exception('keystore failure'));
        expect(await repository.isLoggedIn(), isFalse);
      },
    );
  });

  group('createRequestToken', () {
    test('returns PendingRequestToken when remote succeeds', () async {
      when(() => remoteDataSource.createRequestToken()).thenAnswer(
        (_) async => const RequestTokenModel(
          success: true,
          requestToken: 'req-token-1',
          expiresAt: '2099-12-24 00:00:00 UTC',
        ),
      );

      final result = await repository.createRequestToken();

      expect(result, isA<Success<PendingRequestToken>>());
      expect(
        (result as Success<PendingRequestToken>).data,
        const PendingRequestToken(
          token: 'req-token-1',
          expiresAtRaw: '2099-12-24 00:00:00 UTC',
        ),
      );
    });

    test('returns AuthFailure when remote returns success=false', () async {
      when(() => remoteDataSource.createRequestToken()).thenAnswer(
        (_) async => const RequestTokenModel(
          success: false,
          requestToken: '',
          expiresAt: '',
        ),
      );

      final result = await repository.createRequestToken();

      expect(result, isA<ResultError<PendingRequestToken>>());
      final error = result as ResultError<PendingRequestToken>;
      expect(error.failure, isA<AuthFailure>());
      expect(error.failure.message, AppString.authInvalidSession);
    });

    test(
      'maps connection DioException into NetworkFailure without pre-probes',
      () async {
        when(() => remoteDataSource.createRequestToken()).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: ApiConstants.requestToken),
            type: DioExceptionType.connectionError,
          ),
        );

        final result = await repository.createRequestToken();

        expect(result, isA<ResultError<PendingRequestToken>>());
        expect(
          (result as ResultError<PendingRequestToken>).failure,
          isA<NetworkFailure>(),
        );
      },
    );

    test('maps DioException error into Failure', () async {
      when(() => remoteDataSource.createRequestToken()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.requestToken),
          error: const ServerFailure('TMDB down'),
        ),
      );

      final result = await repository.createRequestToken();

      expect(result, isA<ResultError<PendingRequestToken>>());
      final error = result as ResultError<PendingRequestToken>;
      expect(error.failure, isA<ServerFailure>());
      expect(error.failure.message, 'TMDB down');
    });
  });

  group('pending request token storage', () {
    test('saves, reads, and clears pending token', () async {
      const pending = PendingRequestToken(
        token: 'pending-1',
        expiresAtRaw: '2099-12-24 00:00:00 UTC',
      );
      when(
        () => secureStorage.savePendingRequestToken(
          token: pending.token,
          expiresAt: pending.expiresAtRaw,
        ),
      ).thenAnswer((_) async {});
      when(() => secureStorage.readPendingRequestToken()).thenAnswer(
        (_) async => (token: pending.token, expiresAt: pending.expiresAtRaw),
      );
      when(
        () => secureStorage.clearPendingRequestToken(),
      ).thenAnswer((_) async {});

      await repository.savePendingRequestToken(pending);
      expect(await repository.readPendingRequestToken(), pending);
      await repository.clearPendingRequestToken();

      verify(
        () => secureStorage.savePendingRequestToken(
          token: pending.token,
          expiresAt: pending.expiresAtRaw,
        ),
      ).called(1);
      verify(() => secureStorage.clearPendingRequestToken()).called(1);
    });
  });

  group('createSession', () {
    test('saves and returns session id on success', () async {
      when(() => remoteDataSource.createSession('approved-token')).thenAnswer(
        (_) async => const SessionModel(success: true, sessionId: 'sess-42'),
      );
      when(
        () => secureStorage.saveSessionId('sess-42'),
      ).thenAnswer((_) async {});

      final result = await repository.createSession('approved-token');

      expect(result, isA<Success<String>>());
      expect((result as Success<String>).data, 'sess-42');
      verify(() => secureStorage.saveSessionId('sess-42')).called(1);
    });

    test('rejects blank request token before calling remote', () async {
      final result = await repository.createSession('   ');

      expect(result, isA<ResultError<String>>());
      expect((result as ResultError<String>).failure, isA<AuthFailure>());
      verifyNever(() => remoteDataSource.createSession(any()));
    });

    test(
      'returns AuthFailure and does not save when session is empty',
      () async {
        when(() => remoteDataSource.createSession('approved-token')).thenAnswer(
          (_) async => const SessionModel(success: false, sessionId: ''),
        );

        final result = await repository.createSession('approved-token');

        expect(result, isA<ResultError<String>>());
        expect((result as ResultError<String>).failure, isA<AuthFailure>());
        verifyNever(() => secureStorage.saveSessionId(any()));
      },
    );
  });

  group('getAccountDetails', () {
    test('returns mapped TmdbAccount with resolved avatar URL', () async {
      when(
        () => secureStorage.readSessionId(),
      ).thenAnswer((_) async => 'sess-42');
      when(() => remoteDataSource.getAccountDetails('sess-42')).thenAnswer(
        (_) async => const TmdbAccountModel(
          id: 7,
          username: 'moviefan',
          name: 'Movie Fan',
          avatar: TmdbAccountAvatarWrapperModel(
            tmdb: TmdbAvatarDetailModel(avatarPath: '/avatar.jpg'),
          ),
        ),
      );

      final result = await repository.getAccountDetails();

      expect(result, isA<Success<TmdbAccount>>());
      expect(
        (result as Success<TmdbAccount>).data,
        const TmdbAccount(
          id: 7,
          username: 'moviefan',
          name: 'Movie Fan',
          avatarUrl: '${ApiConstants.imageBaseUrl}/avatar.jpg',
        ),
      );
    });

    test('returns AuthFailure when no session id is stored', () async {
      when(() => secureStorage.readSessionId()).thenAnswer((_) async => null);

      final result = await repository.getAccountDetails();

      expect(result, isA<ResultError<TmdbAccount>>());
      expect((result as ResultError<TmdbAccount>).failure, isA<AuthFailure>());
      verifyNever(() => remoteDataSource.getAccountDetails(any()));
    });
  });

  group('logout, clearLocalSession & discardSession', () {
    test(
      'clearLocalSession clears session, pending token, and user prefs',
      () async {
        when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
        when(
          () => secureStorage.clearPendingRequestToken(),
        ).thenAnswer((_) async {});
        when(
          () => appPreferences.clearUserScopedData(),
        ).thenAnswer((_) async {});

        await repository.clearLocalSession();

        verify(() => secureStorage.clearSessionId()).called(1);
        verify(() => secureStorage.clearPendingRequestToken()).called(1);
        verify(() => appPreferences.clearUserScopedData()).called(1);
      },
    );

    test(
      'discardSession removes matching orphan session without clearing pending token',
      () async {
        when(
          () => secureStorage.readSessionId(),
        ).thenAnswer((_) async => 'orphan-1');
        when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
        when(
          () => remoteDataSource.deleteSession('orphan-1'),
        ).thenAnswer((_) async {});

        await repository.discardSession('orphan-1');

        verify(() => secureStorage.clearSessionId()).called(1);
        verifyNever(() => secureStorage.clearPendingRequestToken());
        verify(() => remoteDataSource.deleteSession('orphan-1')).called(1);
      },
    );

    test(
      'failed session deletion prevents restoration and retries on startup',
      () async {
        bool pending = false;
        when(() => appPreferences.cleanupPending).thenAnswer((_) => pending);
        when(() => appPreferences.markCleanupPending(any())).thenAnswer((
          call,
        ) async {
          pending = call.positionalArguments.single as bool;
        });
        when(
          () => secureStorage.readSessionId(),
        ).thenAnswer((_) async => 'old');
        when(() => secureStorage.clearSessionId()).thenThrow(Exception());
        when(
          () => secureStorage.clearPendingRequestToken(),
        ).thenAnswer((_) async {});
        when(
          () => appPreferences.clearUserScopedData(),
        ).thenAnswer((_) async {});
        when(
          () => remoteDataSource.deleteSession('old'),
        ).thenAnswer((_) async {});
        expect(await repository.logout(), isA<ResultError<void>>());
        expect(pending, isTrue);
        when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
        expect(await repository.isLoggedIn(), isFalse);
        expect(pending, isFalse);
        verify(() => appPreferences.clearUserScopedData()).called(2);
      },
    );

    test(
      'logout clears local tokens & user prefs and fires remote delete',
      () async {
        when(
          () => secureStorage.readSessionId(),
        ).thenAnswer((_) async => 'sess-42');
        when(
          () => remoteDataSource.deleteSession('sess-42'),
        ).thenAnswer((_) async {});
        when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
        when(
          () => secureStorage.clearPendingRequestToken(),
        ).thenAnswer((_) async {});
        when(
          () => appPreferences.clearUserScopedData(),
        ).thenAnswer((_) async {});

        final result = await repository.logout();

        expect(result, const Result<void>.success(null));
        verify(() => remoteDataSource.deleteSession('sess-42')).called(1);
        verify(() => secureStorage.clearSessionId()).called(1);
        verify(() => secureStorage.clearPendingRequestToken()).called(1);
        verify(() => appPreferences.clearUserScopedData()).called(1);
      },
    );

    test(
      'logout still clears local state when remote or storage throws',
      () async {
        when(
          () => secureStorage.readSessionId(),
        ).thenAnswer((_) async => 'sess-42');
        when(() => secureStorage.clearSessionId()).thenAnswer((_) async {});
        when(
          () => secureStorage.clearPendingRequestToken(),
        ).thenAnswer((_) async {});
        when(
          () => appPreferences.clearUserScopedData(),
        ).thenAnswer((_) async {});
        when(
          () => remoteDataSource.deleteSession('sess-42'),
        ).thenThrow(Exception('boom'));

        final result = await repository.logout();

        expect(result, const Result<void>.success(null));
        verify(() => secureStorage.clearSessionId()).called(1);
        verify(() => appPreferences.clearUserScopedData()).called(1);
      },
    );
  });
}
