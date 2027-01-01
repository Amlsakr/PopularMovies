import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/auth_session_notifier.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/core/storage/user_scoped_data_cleaner.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../domain/entities/pending_request_token.dart';
import '../domain/entities/tmdb_account.dart';
import '../domain/repository/auth_repository.dart';
import 'data_source/auth_remote_data_source.dart';
import 'mappers/auth_mappers.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorage _secureStorage;
  final AppPreferences _appPreferences;
  final AuthSessionNotifier _sessionNotifier;
  final NetworkInfo _networkInfo;
  final UserScopedDataCleaner? _userScopedDataCleaner;

  AuthRepositoryImpl(
    this._remoteDataSource,
    this._secureStorage,
    this._appPreferences,
    this._sessionNotifier,
    this._networkInfo, [
    this._userScopedDataCleaner,
  ]);

  @override
  Stream<void> get onSessionExpired => _sessionNotifier.onSessionExpired;

  /// Checks only for local session presence. Validity is established by the
  /// subsequent getAccountDetails call during startup.
  @override
  Future<bool> isLoggedIn() async {
    try {
      if (_appPreferences.cleanupPending) {
        await _clearLocal(clearPendingToken: true);
        return false;
      }
      final sessionId = await _secureStorage.readSessionId();
      return sessionId != null && sessionId.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Result<PendingRequestToken>> createRequestToken() {
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        if (_appPreferences.cleanupPending &&
            !await _clearLocal(clearPendingToken: true)) {
          throw const UnknownFailure(AppString.cleanupFailed);
        }
        final model = await _remoteDataSource.createRequestToken();
        if (!model.success || model.requestToken.isEmpty) {
          throw const AuthFailure(AppString.authInvalidSession);
        }
        return PendingRequestToken(
          token: model.requestToken,
          expiresAtRaw: model.expiresAt,
        );
      },
    );
  }

  @override
  Future<void> savePendingRequestToken(PendingRequestToken pendingToken) =>
      _secureStorage.savePendingRequestToken(
        token: pendingToken.token,
        expiresAt: pendingToken.expiresAtRaw,
      );

  @override
  Future<PendingRequestToken?> readPendingRequestToken() async {
    try {
      if (_appPreferences.cleanupPending) return null;
      final stored = await _secureStorage.readPendingRequestToken();
      if (stored == null) return null;
      return PendingRequestToken(
        token: stored.token,
        expiresAtRaw: stored.expiresAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearPendingRequestToken() async {
    try {
      await _secureStorage.clearPendingRequestToken();
    } catch (_) {}
  }

  @override
  Future<Result<String>> createSession(String approvedRequestToken) async {
    final trimmed = approvedRequestToken.trim();
    if (trimmed.isEmpty) {
      return const Result.error(AuthFailure(AppString.authInvalidSession));
    }

    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        if (_appPreferences.cleanupPending) {
          throw const UnknownFailure(AppString.cleanupFailed);
        }
        final model = await _remoteDataSource.createSession(trimmed);
        if (!model.success || model.sessionId.isEmpty) {
          throw const AuthFailure(AppString.authInvalidSession);
        }
        await _secureStorage.saveSessionId(model.sessionId);
        return model.sessionId;
      },
    );
  }

  @override
  Future<Result<TmdbAccount>> getAccountDetails() async {
    String? sessionId;
    try {
      sessionId = await _secureStorage.readSessionId();
    } catch (_) {
      sessionId = null;
    }
    if (sessionId == null || sessionId.isEmpty) {
      return const Result.error(AuthFailure());
    }

    final activeSessionId = sessionId;
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final model = await _remoteDataSource.getAccountDetails(
          activeSessionId,
        );
        if (model.id <= 0) {
          throw const AuthFailure(AppString.authInvalidSession);
        }
        await _appPreferences.setFavoritesOwner(
          AppConstants.favoritesOwnerForAccount(model.id),
        );
        return model.toEntity();
      },
    );
  }

  @override
  Future<void> clearUserScopedData() async {
    try {
      await _appPreferences.clearUserScopedData();
    } catch (_) {}
  }

  @override
  Future<void> clearLocalSession({bool clearPendingToken = true}) async {
    await _clearLocal(clearPendingToken: clearPendingToken);
  }

  Future<bool> _clearLocal({required bool clearPendingToken}) async {
    // Capture the active owner before clearing prefs so on-disk account
    // favorites are purged on explicit sign-out or 401 expiry.
    String? previousOwner;
    try {
      previousOwner = _appPreferences.favoritesOwner;
    } catch (_) {}

    // A pending marker prevents restoring an old account after an interrupted sign-out.
    try {
      await _appPreferences.markCleanupPending(true);
    } catch (_) {
      // Still attempt every deletion even if preferences are unavailable.
    }
    try {
      await Future.wait<void>([
        Future.sync(_secureStorage.clearSessionId),
        if (clearPendingToken)
          Future.sync(_secureStorage.clearPendingRequestToken),
        if (previousOwner != null &&
            previousOwner.startsWith(AppConstants.favoritesOwnerAccountPrefix))
          Future.sync(() => _userScopedDataCleaner?.clearOwner(previousOwner!)),
        Future.sync(_appPreferences.clearUserScopedData),
      ]);
      await _appPreferences.markCleanupPending(false);
      return true;
    } catch (_) {
      try {
        await _appPreferences.markCleanupPending(true);
      } catch (_) {}
      return false;
    }
  }

  @override
  Future<void> discardSession(String sessionId) async {
    try {
      final current = await _secureStorage.readSessionId();
      if (current == null || current == sessionId) {
        await _secureStorage.clearSessionId();
      }
    } catch (_) {}
    if (sessionId.isNotEmpty) {
      unawaited(_deleteRemoteSessionBestEffort(sessionId));
    }
  }

  @override
  Future<Result<void>> logout() async {
    String? sessionId;
    try {
      sessionId = await _secureStorage.readSessionId();
    } catch (_) {
      sessionId = null;
    }

    final cleared = await _clearLocal(clearPendingToken: true);

    if (sessionId != null && sessionId.isNotEmpty) {
      await _deleteRemoteSessionBestEffort(sessionId);
    }
    return cleared
        ? const Result.success(null)
        : const Result.error(UnknownFailure(AppString.cleanupFailed));
  }

  Future<void> _deleteRemoteSessionBestEffort(String sessionId) async {
    try {
      await _remoteDataSource
          .deleteSession(sessionId)
          .timeout(ApiConstants.logoutTimeout);
    } catch (_) {
      // Best-effort remote session cleanup; local state is already cleared.
    }
  }
}
