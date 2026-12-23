import '../../../../core/error/result.dart';
import '../entities/pending_request_token.dart';
import '../entities/tmdb_account.dart';

abstract interface class AuthRepository {
  Stream<void> get onSessionExpired;
  /// Returns whether a session ID is stored locally.
  ///
  /// This does not prove that the session is valid; callers must validate it
  /// with [getAccountDetails].
  Future<bool> isLoggedIn();
  Future<Result<PendingRequestToken>> createRequestToken();
  Future<void> savePendingRequestToken(PendingRequestToken pendingToken);
  Future<PendingRequestToken?> readPendingRequestToken();
  Future<void> clearPendingRequestToken();
  Future<Result<String>> createSession(String approvedRequestToken);
  Future<Result<TmdbAccount>> getAccountDetails();
  Future<void> clearLocalSession({bool clearPendingToken = true});
  Future<void> clearUserScopedData();
  Future<void> discardSession(String sessionId);
  Future<Result<void>> logout();
}
