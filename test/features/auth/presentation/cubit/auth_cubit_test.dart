import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/auth_session_notifier.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/auth/data/services/auth_external_flow_service.dart';
import 'package:popular_movies/features/auth/domain/entities/pending_request_token.dart';
import 'package:popular_movies/features/auth/domain/entities/tmdb_account.dart';
import 'package:popular_movies/features/auth/domain/repository/auth_repository.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAuthDeepLinkService extends Mock implements AuthDeepLinkService {}

class _MockAuthUrlLauncher extends Mock implements AuthUrlLauncher {}

void main() {
  late _MockAuthRepository repository;
  late _MockAuthDeepLinkService deepLinkService;
  late _MockAuthUrlLauncher urlLauncher;
  late AuthSessionNotifier sessionNotifier;
  late StreamController<Uri> linkController;

  const testAccount = TmdbAccount(
    id: 1,
    username: 'cinema_lover',
    name: 'Cinema Lover',
  );

  const validPendingToken = PendingRequestToken(
    token: 'req-123',
    expiresAtRaw: '2099-12-31 23:59:59 UTC',
  );

  const expiredPendingToken = PendingRequestToken(
    token: 'expired-123',
    expiresAtRaw: '2020-01-01 00:00:00 UTC',
  );

  final realDeepLinkService = AppLinksAuthDeepLinkService();

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://www.themoviedb.org'));
    registerFallbackValue(validPendingToken);
  });

  setUp(() {
    repository = _MockAuthRepository();
    deepLinkService = _MockAuthDeepLinkService();
    urlLauncher = _MockAuthUrlLauncher();
    sessionNotifier = AuthSessionNotifier();
    linkController = StreamController<Uri>.broadcast();

    when(
      () => repository.onSessionExpired,
    ).thenAnswer((_) => sessionNotifier.onSessionExpired);
    when(
      () => deepLinkService.uriLinkStream,
    ).thenAnswer((_) => linkController.stream);
    when(() => deepLinkService.getInitialLink()).thenAnswer((_) async => null);
    when(() => deepLinkService.parseCallbackUri(any())).thenAnswer(
      (invocation) => realDeepLinkService.parseCallbackUri(
        invocation.positionalArguments.first as Uri,
      ),
    );
    when(() => urlLauncher.buildAuthenticateUri(any())).thenAnswer(
      (invocation) => ApiConstants.tmdbAuthenticateUri(
        invocation.positionalArguments.first as String,
        AppConstants.authCallbackUrl,
      ),
    );
    when(
      () => urlLauncher.signUpUri,
    ).thenReturn(Uri.parse(ApiConstants.tmdbSignUpUrl));
    when(
      () => repository.savePendingRequestToken(any()),
    ).thenAnswer((_) async {});
    when(
      () => repository.readPendingRequestToken(),
    ).thenAnswer((_) async => null);
    when(() => repository.clearPendingRequestToken()).thenAnswer((_) async {});
    when(
      () => repository.clearLocalSession(
        clearPendingToken: any(named: 'clearPendingToken'),
      ),
    ).thenAnswer((_) async {});
    when(() => repository.clearUserScopedData()).thenAnswer((_) async {});
    when(() => repository.discardSession(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    sessionNotifier.dispose();
    await linkController.close();
  });

  AuthCubit buildCubit() => AuthCubit.withDurations(
    repository,
    deepLinkService,
    urlLauncher,
    Duration.zero,
    const Duration(milliseconds: 25),
  );

  group('checkAuth', () {
    blocTest<AuthCubit, AuthState>(
      'validates session and emits authenticated with account on startup',
      build: buildCubit,
      setUp: () {
        when(() => repository.isLoggedIn()).thenAnswer((_) async => true);
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) => cubit.checkAuth(),
      expect: () => const [
        AuthState(status: AuthStatus.authenticated, account: testAccount),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'shows a retryable session validation error when offline',
      build: buildCubit,
      setUp: () {
        when(() => repository.isLoggedIn()).thenAnswer((_) async => true);
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      },
      act: (cubit) => cubit.checkAuth(),
      expect: () => const [
        AuthState(
          status: AuthStatus.sessionValidationError,
          errorMessage: AppString.noInternetConnection,
          errorNonce: 1,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'evicts session directly without Home flash when startup returns AuthFailure',
      build: buildCubit,
      setUp: () {
        when(() => repository.isLoggedIn()).thenAnswer((_) async => true);
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.error(AuthFailure()));
      },
      act: (cubit) => cubit.checkAuth(),
      expect: () => const [
        AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: AppString.authSessionExpired,
          errorNonce: 1,
        ),
      ],
      verify: (_) {
        verify(() => repository.clearLocalSession()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'handles cold-start approved callback matching persisted pending token',
      build: buildCubit,
      setUp: () {
        when(() => repository.isLoggedIn()).thenAnswer((_) async => false);
        when(
          () => repository.readPendingRequestToken(),
        ).thenAnswer((_) async => validPendingToken);
        when(() => deepLinkService.getInitialLink()).thenAnswer(
          (_) async => Uri.parse(
            'prandana://auth/callback?request_token=req-123&approved=true',
          ),
        );
        when(
          () => repository.createSession('req-123'),
        ).thenAnswer((_) async => const Result.success('sess-cold'));
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) => cubit.checkAuth(),
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(status: AuthStatus.authenticated, account: testAccount),
      ],
      verify: (_) {
        verify(() => repository.clearPendingRequestToken()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'does not freeze on SplashScreen when cold-start initialLink is stale',
      build: buildCubit,
      setUp: () {
        when(() => repository.isLoggedIn()).thenAnswer((_) async => true);
        when(
          () => repository.readPendingRequestToken(),
        ).thenAnswer((_) async => null);
        when(() => deepLinkService.getInitialLink()).thenAnswer(
          (_) async => Uri.parse(
            'prandana://auth/callback?request_token=stale-123&approved=true',
          ),
        );
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) => cubit.checkAuth(),
      expect: () => const [
        AuthState(status: AuthStatus.authenticated, account: testAccount),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'falls back to unauthenticated if startup check throws unexpectedly',
      build: buildCubit,
      setUp: () {
        when(
          () => repository.isLoggedIn(),
        ).thenThrow(Exception('unexpected storage crash'));
      },
      act: (cubit) => cubit.checkAuth(),
      expect: () => const [AuthState(status: AuthStatus.unauthenticated)],
    );
  });

  group('signInWithTmdb, callback, retries & security guards', () {
    blocTest<AuthCubit, AuthState>(
      'creates token, opens TMDB auth URL, and completes session on approval',
      build: buildCubit,
      setUp: () {
        when(
          () => repository.createRequestToken(),
        ).thenAnswer((_) async => const Result.success(validPendingToken));
        when(
          () => urlLauncher.launchExternalUri(any()),
        ).thenAnswer((_) async => true);
        when(
          () => repository.createSession('req-123'),
        ).thenAnswer((_) async => const Result.success('sess-123'));
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) async {
        await cubit.signInWithTmdb();
        await cubit.handleAuthCallbackUri(
          Uri.parse(
            'prandana://auth/callback?request_token=req-123&approved=true',
          ),
        );
        // Duplicate callback with the same token should be ignored.
        await cubit.handleAuthCallbackUri(
          Uri.parse(
            'prandana://auth/callback?request_token=req-123&approved=true',
          ),
        );
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          isAwaitingApproval: true,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(status: AuthStatus.authenticated, account: testAccount),
      ],
      verify: (_) {
        final expectedUri = ApiConstants.tmdbAuthenticateUri(
          'req-123',
          AppConstants.authCallbackUrl,
        );
        verify(
          () => repository.savePendingRequestToken(validPendingToken),
        ).called(1);
        verify(() => urlLauncher.launchExternalUri(expectedUri)).called(1);
        verify(() => repository.createSession('req-123')).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'retains approved token on transient createSession error so retryLastAction succeeds without reopening browser',
      build: buildCubit,
      setUp: () {
        var attempt = 0;
        when(
          () => repository.createRequestToken(),
        ).thenAnswer((_) async => const Result.success(validPendingToken));
        when(
          () => urlLauncher.launchExternalUri(any()),
        ).thenAnswer((_) async => true);
        when(() => repository.createSession('req-123')).thenAnswer((_) async {
          attempt++;
          if (attempt == 1) {
            return const Result.error(NetworkFailure());
          }
          return const Result.success('sess-retry-ok');
        });
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) async {
        await cubit.signInWithTmdb();
        await cubit.handleAuthCallbackUri(
          Uri.parse(
            'prandana://auth/callback?request_token=req-123&approved=true',
          ),
        );
        await cubit.retryLastAction();
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          isAwaitingApproval: true,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(
          status: AuthStatus.unauthenticated,
          failedAction: AuthFlowAction.signIn,
          errorMessage: AppString.noInternetConnection,
          errorNonce: 1,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          errorNonce: 1,
        ),
        AuthState(
          status: AuthStatus.authenticated,
          account: testAccount,
          errorNonce: 1,
        ),
      ],
      verify: (_) {
        verify(() => urlLauncher.launchExternalUri(any())).called(1);
        verify(() => repository.createSession('req-123')).called(2);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'ignores unrequested callback token (CSRF / session fixation guard)',
      build: buildCubit,
      act: (cubit) => cubit.handleAuthCallbackUri(
        Uri.parse(
          'prandana://auth/callback?request_token=evil-token&approved=true',
        ),
      ),
      expect: () => const <AuthState>[],
      verify: (_) {
        verifyNever(() => repository.createSession(any()));
      },
    );

    blocTest<AuthCubit, AuthState>(
      'rejects expired pending request token',
      build: buildCubit,
      setUp: () {
        when(
          () => repository.readPendingRequestToken(),
        ).thenAnswer((_) async => expiredPendingToken);
      },
      act: (cubit) => cubit.handleAuthCallbackUri(
        Uri.parse(
          'prandana://auth/callback?request_token=expired-123&approved=true',
        ),
      ),
      expect: () => const [
        AuthState(
          status: AuthStatus.unauthenticated,
          failedAction: AuthFlowAction.signIn,
          errorMessage: AppString.authTokenExpired,
          errorNonce: 1,
        ),
      ],
      verify: (_) {
        verifyNever(() => repository.createSession(any()));
        verify(() => repository.clearPendingRequestToken()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'emits authCancelled when denied callback arrives for active attempt',
      build: buildCubit,
      setUp: () {
        when(
          () => repository.readPendingRequestToken(),
        ).thenAnswer((_) async => validPendingToken);
      },
      act: (cubit) => cubit.handleAuthCallbackUri(
        Uri.parse('prandana://auth/callback?request_token=req-123&denied=true'),
      ),
      expect: () => const [
        AuthState(
          status: AuthStatus.unauthenticated,
          failedAction: AuthFlowAction.signIn,
          errorMessage: AppString.authCancelled,
          errorNonce: 1,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'exits spinner and rejects late approval after resume grace period',
      build: buildCubit,
      setUp: () {
        when(
          () => repository.createRequestToken(),
        ).thenAnswer((_) async => const Result.success(validPendingToken));
        when(
          () => urlLauncher.launchExternalUri(any()),
        ).thenAnswer((_) async => true);
        when(
          () => repository.createSession('req-123'),
        ).thenAnswer((_) async => const Result.success('sess-split'));
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) async {
        await cubit.signInWithTmdb();
        cubit.onAppResumed();
        await Future<void>.delayed(const Duration(milliseconds: 60));
        await cubit.handleAuthCallbackUri(
          Uri.parse(
            'prandana://auth/callback?request_token=req-123&approved=true',
          ),
        );
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          isAwaitingApproval: true,
        ),
        AuthState(
          status: AuthStatus.unauthenticated,
          failedAction: AuthFlowAction.signIn,
          errorMessage: AppString.authCancelled,
          errorNonce: 1,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'discards orphan session without wiping pending token if cancelAuthorization races with createSession',
      build: buildCubit,
      setUp: () {
        final sessionCompleter = Completer<Result<String>>();
        when(
          () => repository.createRequestToken(),
        ).thenAnswer((_) async => const Result.success(validPendingToken));
        when(
          () => urlLauncher.launchExternalUri(any()),
        ).thenAnswer((_) async => true);
        when(
          () => repository.createSession('req-123'),
        ).thenAnswer((_) => sessionCompleter.future);
        Future<void>.delayed(const Duration(milliseconds: 20)).then(
          (_) => sessionCompleter.complete(const Result.success('late-sess')),
        );
      },
      act: (cubit) async {
        await cubit.signInWithTmdb();
        final callbackFuture = cubit.handleAuthCallbackUri(
          Uri.parse(
            'prandana://auth/callback?request_token=req-123&approved=true',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        cubit.cancelAuthorization();
        await callbackFuture;
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          isAwaitingApproval: true,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(status: AuthStatus.unauthenticated),
      ],
      verify: (_) {
        verify(() => repository.discardSession('late-sess')).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'deduplicates concurrent 401 session-expired notifications',
      build: buildCubit,
      setUp: () {
        when(() => repository.isLoggedIn()).thenAnswer((_) async => true);
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
        when(() => repository.clearLocalSession()).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        });
      },
      act: (cubit) async {
        await cubit.checkAuth();
        sessionNotifier.notifySessionExpired();
        sessionNotifier.notifySessionExpired();
        await Future<void>.delayed(const Duration(milliseconds: 50));
      },
      expect: () => const [
        AuthState(status: AuthStatus.authenticated, account: testAccount),
        AuthState(
          status: AuthStatus.unauthenticated,
          failedAction: AuthFlowAction.signIn,
          errorMessage: AppString.authSessionExpired,
          errorNonce: 1,
        ),
      ],
      verify: (_) {
        verify(() => repository.clearLocalSession()).called(1);
      },
    );
  });

  group('refreshAccountDetails, signUp, guest & logout', () {
    blocTest<AuthCubit, AuthState>(
      'refreshAccountIfNeeded emits loading then loaded account',
      build: buildCubit,
      seed: () => const AuthState(status: AuthStatus.authenticated),
      setUp: () {
        when(
          () => repository.getAccountDetails(),
        ).thenAnswer((_) async => const Result.success(testAccount));
      },
      act: (cubit) => cubit.refreshAccountIfNeeded(),
      expect: () => const [
        AuthState(status: AuthStatus.authenticated, isAccountLoading: true),
        AuthState(status: AuthStatus.authenticated, account: testAccount),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'retryLastAction retries signUpWithTmdb after sign-up browser launch fails',
      build: buildCubit,
      setUp: () {
        var calls = 0;
        when(() => urlLauncher.launchExternalUri(any())).thenAnswer((_) async {
          calls++;
          return calls > 1;
        });
      },
      act: (cubit) async {
        await cubit.signUpWithTmdb();
        await cubit.retryLastAction();
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signUp,
        ),
        AuthState(
          status: AuthStatus.unauthenticated,
          failedAction: AuthFlowAction.signUp,
          errorMessage: AppString.authFailedToOpenBrowser,
          errorNonce: 1,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signUp,
          errorNonce: 1,
        ),
        AuthState(
          status: AuthStatus.unauthenticated,
          showSignUpReturnPrompt: true,
          errorNonce: 1,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'signInFromGuest clears guest user data and guards duplicate calls',
      build: buildCubit,
      seed: () => const AuthState(status: AuthStatus.guest),
      setUp: () {
        when(
          () => repository.createRequestToken(),
        ).thenAnswer((_) async => const Result.success(validPendingToken));
        when(
          () => urlLauncher.launchExternalUri(any()),
        ).thenAnswer((_) async => true);
      },
      act: (cubit) async {
        await cubit.signInFromGuest();
        await cubit.signInFromGuest();
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          isAwaitingApproval: true,
        ),
      ],
      verify: (_) {
        verify(() => repository.clearUserScopedData()).called(1);
        verify(() => repository.createRequestToken()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'logout guards concurrent calls and transitions to unauthenticated even if repository throws',
      build: buildCubit,
      seed: () => const AuthState(
        status: AuthStatus.authenticated,
        account: testAccount,
      ),
      setUp: () {
        when(() => repository.logout()).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          throw Exception('storage failure');
        });
      },
      act: (cubit) async {
        await Future.wait([cubit.logout(), cubit.logout()]);
      },
      expect: () => const [
        AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: AppString.cleanupFailed,
          errorNonce: 1,
        ),
      ],
      verify: (_) {
        verify(() => repository.logout()).called(1);
      },
    );
  });
}
