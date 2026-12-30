import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

/// Resolves the currently signed-in TMDB `(accountId, sessionId)` pair from
/// local storage without introducing feature-to-feature dependencies.
@lazySingleton
class TmdbAccountSessionResolver {
  const TmdbAccountSessionResolver(this._secureStorage, this._appPreferences);

  final SecureStorage _secureStorage;
  final AppPreferences _appPreferences;

  Future<({int accountId, String sessionId})?> getActiveSession() async {
    if (_appPreferences.cleanupPending) return null;
    final owner = _appPreferences.favoritesOwner;
    if (!owner.startsWith(AppConstants.favoritesOwnerAccountPrefix)) {
      return null;
    }
    final accountId = int.tryParse(
      owner.substring(AppConstants.favoritesOwnerAccountPrefix.length),
    );
    if (accountId == null || accountId <= 0) return null;

    final sessionId = await _secureStorage.readSessionId();
    if (sessionId == null || sessionId.isEmpty) return null;
    return (accountId: accountId, sessionId: sessionId);
  }
}
