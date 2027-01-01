import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../domain/entities/pending_request_token.dart';
import '../../domain/entities/tmdb_account.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/services/auth_external_flow_service.dart';
import 'auth_state.dart';

export 'auth_state.dart';

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final AuthDeepLinkService _deepLinkService;
  final AuthUrlLauncher _urlLauncher;
  final Duration _minSplashDuration;
  final Duration _resumeGraceDuration;

  static const Duration _defaultMinSplashDuration = Duration(
    milliseconds: 1200,
  );
  static const Duration _defaultResumeGraceDuration = Duration(seconds: 2);
  static const Duration _startupAccountTimeout = Duration(seconds: 6);

  int _flowId = 0;
  StreamSubscription<Uri>? _deepLinkSub;
  StreamSubscription<void>? _sessionExpiredSub;
  Timer? _resumeGraceTimer;
  PendingRequestToken? _pendingRequestToken;
  PendingRequestToken? _approvedTokenPendingSession;
  final Set<String> _consumedTokens = <String>{};
  bool _isCheckingAuth = false;
  bool _isLoadingAccount = false;
  bool _isLoggingOut = false;
  bool _isCompletingCallback = false;
  bool _isHandlingSessionExpiry = false;

  @factoryMethod
  AuthCubit(
    AuthRepository authRepository,
    AuthDeepLinkService deepLinkService,
    AuthUrlLauncher urlLauncher,
  ) : this.withDurations(
        authRepository,
        deepLinkService,
        urlLauncher,
        _defaultMinSplashDuration,
        _defaultResumeGraceDuration,
      );

  @visibleForTesting
  AuthCubit.withDurations(
    this._authRepository,
    this._deepLinkService,
    this._urlLauncher,
    this._minSplashDuration,
    this._resumeGraceDuration,
  ) : super(const AuthState());

  Future<void> checkAuth() async {
    if (_isCheckingAuth) return;
    _isCheckingAuth = true;

    try {
      await _deepLinkSub?.cancel();
      _deepLinkSub = _deepLinkService.uriLinkStream.listen(
        handleAuthCallbackUri,
        onError: (_) {},
      );

      await _sessionExpiredSub?.cancel();
      _sessionExpiredSub = _authRepository.onSessionExpired.listen(
        (_) => unawaited(onSessionExpired()),
      );

      final results = await Future.wait([
        _authRepository.isLoggedIn(),
        _safeGetInitialLink(),
        Future<void>.delayed(_minSplashDuration),
      ]);

      final isLoggedIn = results[0] as bool;
      final initialLink = results[1] as Uri?;

      if (isClosed) return;

      if (initialLink != null &&
          _deepLinkService.parseCallbackUri(initialLink)
              is! AuthCallbackIgnored) {
        await handleAuthCallbackUri(initialLink);
        if (isClosed) return;
        if (state.status != AuthStatus.initial) {
          return;
        }
      }

      if (isLoggedIn) {
        await _validateSessionOnStartup();
      } else {
        _emitSafe(const AuthState(status: AuthStatus.unauthenticated));
      }
    } catch (_) {
      _emitSafe(const AuthState(status: AuthStatus.unauthenticated));
    } finally {
      _isCheckingAuth = false;
    }
  }

  bool _isValidatingSession = false;

  Future<void> _validateSessionOnStartup({bool emitLoading = false}) async {
    if (_isValidatingSession) return;
    _isValidatingSession = true;
    if (emitLoading) {
      _emitSafe(
        AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
          errorNonce: state.errorNonce,
        ),
      );
    }
    final flowId = _flowId;
    Result<TmdbAccount> accountResult;
    try {
      accountResult = await _authRepository.getAccountDetails().timeout(
        _startupAccountTimeout,
        onTimeout: () => const Result.error(TimeoutFailure()),
      );
    } catch (_) {
      accountResult = const Result.error(UnknownFailure());
    } finally {
      _isValidatingSession = false;
    }

    if (isClosed || flowId != _flowId) return;

    switch (accountResult) {
      case Success<TmdbAccount>(:final data):
        _emitSafe(
          AuthState(
            status: AuthStatus.authenticated,
            account: data,
            errorNonce: state.errorNonce,
          ),
        );
      case ResultError<TmdbAccount>(:final failure):
        if (failure is AuthFailure) {
          await _authRepository.clearLocalSession();
          if (isClosed || flowId != _flowId) return;
          _emitError(AppString.authSessionExpired);
          return;
        }
        _emitSafe(
          AuthState(
            status: AuthStatus.sessionValidationError,
            errorMessage: failure.message,
            errorNonce: state.errorNonce + 1,
          ),
        );
    }
  }

  Future<void> retryLastAction() async {
    if (state.isAuthorizing || _isLoggingOut || _isValidatingSession) return;

    if (state.status == AuthStatus.sessionValidationError) {
      await _validateSessionOnStartup(emitLoading: true);
      return;
    }

    final retryToken = _approvedTokenPendingSession;
    if (retryToken != null) {
      if (retryToken.isExpired) {
        _approvedTokenPendingSession = null;
        await _clearPendingToken();
        _emitError(AppString.authTokenExpired, action: AuthFlowAction.signIn);
        return;
      }
      await _completeApprovedToken(retryToken);
      return;
    }

    if (state.failedAction == AuthFlowAction.signUp) {
      await signUpWithTmdb();
      return;
    }

    await signInWithTmdb();
  }

  Future<void> signInWithTmdb() async {
    if (state.isAuthorizing || _isLoggingOut) return;

    final flowId = ++_flowId;
    _cancelResumeGraceTimer();
    _approvedTokenPendingSession = null;

    _emitSafe(
      AuthState(
        status: AuthStatus.authorizing,
        activeAction: AuthFlowAction.signIn,
        errorNonce: state.errorNonce,
      ),
    );

    final tokenResult = await _authRepository.createRequestToken();
    if (isClosed || flowId != _flowId) return;

    switch (tokenResult) {
      case ResultError<PendingRequestToken>(:final failure):
        await _clearPendingToken();
        if (isClosed || flowId != _flowId) return;
        _emitError(failure.message, action: AuthFlowAction.signIn);
        return;
      case Success<PendingRequestToken>(:final data):
        await _authRepository.savePendingRequestToken(data);
        if (isClosed || flowId != _flowId) return;

        final authUri = _urlLauncher.buildAuthenticateUri(data.token);
        final launched = await _urlLauncher.launchExternalUri(authUri);
        if (isClosed || flowId != _flowId) return;

        if (!launched) {
          await _clearPendingToken();
          if (isClosed || flowId != _flowId) return;
          _emitError(
            AppString.authFailedToOpenBrowser,
            action: AuthFlowAction.signIn,
          );
          return;
        }

        _pendingRequestToken = data;
        _emitSafe(state.copyWith(isAwaitingApproval: true));
    }
  }

  Future<void> signUpWithTmdb() async {
    if (state.isAuthorizing || _isLoggingOut) return;

    final flowId = ++_flowId;
    _cancelResumeGraceTimer();

    _emitSafe(
      AuthState(
        status: AuthStatus.authorizing,
        activeAction: AuthFlowAction.signUp,
        errorNonce: state.errorNonce,
      ),
    );

    final launched = await _urlLauncher.launchExternalUri(
      _urlLauncher.signUpUri,
    );
    if (isClosed || flowId != _flowId) return;

    if (!launched) {
      _emitError(
        AppString.authFailedToOpenBrowser,
        action: AuthFlowAction.signUp,
      );
      return;
    }

    _emitSafe(
      AuthState(
        status: AuthStatus.unauthenticated,
        showSignUpReturnPrompt: true,
        errorNonce: state.errorNonce,
      ),
    );
  }

  void dismissSignUpPrompt() {
    if (!state.showSignUpReturnPrompt) return;
    _emitSafe(state.copyWith(showSignUpReturnPrompt: false));
  }

  void onAppResumed() {
    if (!state.isAuthorizing ||
        !state.isAwaitingApproval ||
        _isCompletingCallback) {
      return;
    }

    _cancelResumeGraceTimer();
    final flowId = _flowId;
    _resumeGraceTimer = Timer(_resumeGraceDuration, () {
      if (isClosed || flowId != _flowId) return;
      if (!state.isAuthorizing ||
          !state.isAwaitingApproval ||
          _isCompletingCallback) {
        return;
      }

      // Exit the blocking spinner and discard the abandoned token. A callback
      // arriving after this point must not silently create a session from a
      // login attempt the user has already left.
      ++_flowId;
      _pendingRequestToken = null;
      unawaited(_authRepository.clearPendingRequestToken());
      _emitError(AppString.authCancelled, action: AuthFlowAction.signIn);
    });
  }

  Future<void> handleAuthCallbackUri(Uri uri) async {
    final parsed = _deepLinkService.parseCallbackUri(uri);
    if (parsed is AuthCallbackIgnored) return;
    if (state.isAuthenticated) return;

    _cancelResumeGraceTimer();
    final pending =
        _pendingRequestToken ??
        _approvedTokenPendingSession ??
        await _authRepository.readPendingRequestToken();
    if (isClosed || state.isAuthenticated) return;

    switch (parsed) {
      case AuthCallbackIgnored():
        return;
      case AuthCallbackCancelled():
        if (pending == null && !state.isAwaitingApproval) return;
        ++_flowId;
        _approvedTokenPendingSession = null;
        await _clearPendingToken();
        _emitError(AppString.authCancelled, action: AuthFlowAction.signIn);
        return;
      case AuthCallbackApproved(:final requestToken):
        if (pending == null || pending.token != requestToken) {
          return;
        }

        if (pending.isExpired) {
          ++_flowId;
          _approvedTokenPendingSession = null;
          await _clearPendingToken();
          _emitError(AppString.authTokenExpired, action: AuthFlowAction.signIn);
          return;
        }

        if (_isCompletingCallback || _consumedTokens.contains(requestToken)) {
          return;
        }

        await _completeApprovedToken(pending);
    }
  }

  Future<void> _completeApprovedToken(PendingRequestToken approvedToken) async {
    if (_isCompletingCallback ||
        _consumedTokens.contains(approvedToken.token)) {
      return;
    }

    final flowId = ++_flowId;
    _isCompletingCallback = true;
    _pendingRequestToken = approvedToken;
    _approvedTokenPendingSession = approvedToken;

    _emitSafe(
      AuthState(
        status: AuthStatus.authorizing,
        activeAction: AuthFlowAction.signIn,
        isAwaitingApproval: false,
        errorNonce: state.errorNonce,
      ),
    );

    final sessionResult = await _authRepository.createSession(
      approvedToken.token,
    );
    if (isClosed || flowId != _flowId) {
      if (sessionResult is Success<String>) {
        unawaited(_authRepository.discardSession(sessionResult.data));
      }
      _isCompletingCallback = false;
      return;
    }

    switch (sessionResult) {
      case ResultError<String>(:final failure):
        _isCompletingCallback = false;
        if (failure is AuthFailure) {
          _consumedTokens.add(approvedToken.token);
          _approvedTokenPendingSession = null;
          await _clearPendingToken();
        }
        if (isClosed || flowId != _flowId) return;
        _emitError(failure.message, action: AuthFlowAction.signIn);
        return;
      case Success<String>():
        _consumedTokens.add(approvedToken.token);
        _approvedTokenPendingSession = null;
        await _clearPendingToken();
        if (isClosed || flowId != _flowId) {
          _isCompletingCallback = false;
          return;
        }

        final accountResult = await _authRepository.getAccountDetails();
        if (isClosed || flowId != _flowId) {
          _isCompletingCallback = false;
          return;
        }
        _isCompletingCallback = false;

        switch (accountResult) {
          case Success<TmdbAccount>(:final data):
            _emitSafe(
              AuthState(
                status: AuthStatus.authenticated,
                account: data,
                errorNonce: state.errorNonce,
              ),
            );
          case ResultError<TmdbAccount>(:final failure):
            if (failure is AuthFailure) {
              await _authRepository.clearLocalSession();
              if (isClosed || flowId != _flowId) return;
              _emitError(
                AppString.authSessionExpired,
                action: AuthFlowAction.signIn,
              );
              return;
            }
            _emitSafe(
              AuthState(
                status: AuthStatus.authenticated,
                accountErrorMessage: failure.message,
                errorNonce: state.errorNonce,
              ),
            );
        }
    }
  }

  void cancelAuthorization() {
    if (!state.isAuthorizing) return;
    ++_flowId;
    _cancelResumeGraceTimer();
    _approvedTokenPendingSession = null;
    unawaited(_clearPendingToken());
    _emitSafe(
      AuthState(
        status: AuthStatus.unauthenticated,
        errorNonce: state.errorNonce,
      ),
    );
  }

  /// Guest mode is in-memory only, so a restart returns to the welcome screen.
  void continueAsGuest() {
    if (_isLoggingOut) return;
    ++_flowId;
    _cancelResumeGraceTimer();
    _approvedTokenPendingSession = null;
    unawaited(_clearPendingToken());
    // A validation error can leave a stored session while the user is on the
    // welcome screen. Clear it before entering guest mode as well.
    unawaited(_authRepository.clearLocalSession());
    _emitSafe(
      AuthState(status: AuthStatus.guest, errorNonce: state.errorNonce),
    );
  }

  Future<void> signInFromGuest() async {
    if (state.isAuthorizing || _isLoggingOut) return;
    await _authRepository.clearUserScopedData();
    if (isClosed || state.isAuthorizing || _isLoggingOut) return;
    await signInWithTmdb();
  }

  Future<void> logout() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;
    ++_flowId;
    _cancelResumeGraceTimer();
    _pendingRequestToken = null;
    _approvedTokenPendingSession = null;
    _consumedTokens.clear();

    bool failed = false;
    try {
      failed = await _authRepository.logout() is ResultError<void>;
    } catch (_) {
      failed = true;
    } finally {
      _isLoggingOut = false;
      _emitSafe(
        AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: failed ? AppString.cleanupFailed : null,
          errorNonce: state.errorNonce + (failed ? 1 : 0),
        ),
      );
    }
  }

  Future<void> onSessionExpired() async {
    // A 401 can arrive while the newly-created session is being validated,
    // before the Cubit reaches authenticated. Handle that case as well so the
    // session cannot remain stored behind an authorizing screen.
    if (_isHandlingSessionExpiry ||
        (!state.isAuthenticated && !_isCompletingCallback)) {
      return;
    }
    _isHandlingSessionExpiry = true;
    ++_flowId;
    _cancelResumeGraceTimer();
    _pendingRequestToken = null;
    _approvedTokenPendingSession = null;

    try {
      await _authRepository.clearLocalSession();
      _emitError(AppString.authSessionExpired, action: AuthFlowAction.signIn);
    } finally {
      _isHandlingSessionExpiry = false;
    }
  }

  Future<void> refreshAccountIfNeeded() async {
    if (!state.isAuthenticated || state.account != null || _isLoadingAccount) {
      return;
    }
    await refreshAccountDetails();
  }

  Future<void> refreshAccountDetails() async {
    if (_isLoadingAccount || !state.isAuthenticated) return;

    final flowId = _flowId;
    _isLoadingAccount = true;
    _emitSafe(state.copyWith(isAccountLoading: true, clearAccountError: true));

    try {
      final result = await _authRepository.getAccountDetails();
      if (isClosed || flowId != _flowId || !state.isAuthenticated) return;

      switch (result) {
        case Success<TmdbAccount>(:final data):
          _emitSafe(
            state.copyWith(
              account: data,
              isAccountLoading: false,
              clearAccountError: true,
            ),
          );
        case ResultError<TmdbAccount>(:final failure):
          if (failure is AuthFailure) {
            _emitSafe(state.copyWith(isAccountLoading: false));
            await onSessionExpired();
            return;
          }
          _emitSafe(
            state.copyWith(
              isAccountLoading: false,
              accountErrorMessage: failure.message,
            ),
          );
      }
    } finally {
      _isLoadingAccount = false;
    }
  }

  Future<void> _clearPendingToken() async {
    _pendingRequestToken = null;
    await _authRepository.clearPendingRequestToken();
  }

  void _cancelResumeGraceTimer() {
    _resumeGraceTimer?.cancel();
    _resumeGraceTimer = null;
  }

  Future<Uri?> _safeGetInitialLink() async {
    try {
      return await _deepLinkService.getInitialLink();
    } catch (_) {
      return null;
    }
  }

  void _emitError(String message, {AuthFlowAction? action}) {
    _emitSafe(
      AuthState(
        status: AuthStatus.unauthenticated,
        failedAction: action,
        errorMessage: message,
        errorNonce: state.errorNonce + 1,
      ),
    );
  }

  void _emitSafe(AuthState next) {
    if (!isClosed) emit(next);
  }

  @disposeMethod
  @override
  Future<void> close() async {
    _cancelResumeGraceTimer();
    await _deepLinkSub?.cancel();
    await _sessionExpiredSub?.cancel();
    return super.close();
  }
}
