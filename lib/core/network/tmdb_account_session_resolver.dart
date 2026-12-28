import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';

/// Resolves the currently signed-in TMDB `(accountId, sessionId)` pair from
/// local storage without introducing feature-to-feature dependencies.
@lazySingleton
class TmdbAccountSessionResolver {
  const TmdbAccountSessionResolver(this._secureStorage, this._appPreferences);

  final SecureStorage _secureStorage;
  final AppPreferences _appPreferences;

  static const String _accountOwnerPrefix = 'account_';

  Future<({int accountId, String sessionId})?> getActiveSession() async {
    final owner = _appPreferences.favoritesOwner;
    if (!owner.startsWith(_accountOwnerPrefix)) return null;
    final accountId = int.tryParse(owner.substring(_accountOwnerPrefix.length));
    if (accountId == null || accountId <= 0) return null;

    final sessionId = await _secureStorage.readSessionId();
    if (sessionId == null || sessionId.isEmpty) return null;
    return (accountId: accountId, sessionId: sessionId);
  }
}
