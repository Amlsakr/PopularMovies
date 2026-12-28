import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/tmdb_account_session_resolver.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';

import '../datasource/favorites_remote_data_source.dart';

/// Lightweight service that syncs favorite add/remove mutations with TMDB when
/// the user is signed in, without introducing circular dependencies between
/// `FavoritesRepository` and the media details repositories.
@lazySingleton
class FavoritesRemoteSync {
  FavoritesRemoteSync(
    this._remoteDataSource,
    SecureStorage secureStorage,
    AppPreferences appPreferences,
    this._networkInfo, [
    TmdbAccountSessionResolver? sessionResolver,
  ]) : _sessionResolver =
           sessionResolver ??
           TmdbAccountSessionResolver(secureStorage, appPreferences);

  final FavoritesRemoteDataSource _remoteDataSource;
  final TmdbAccountSessionResolver _sessionResolver;
  final NetworkInfo _networkInfo;

  Future<({int accountId, String sessionId})?> getActiveSession() =>
      _sessionResolver.getActiveSession();

  /// Syncs a single favorite mutation to TMDB if signed in.
  ///
  /// For guests (no active TMDB session), this is a no-op.
  /// When signed in and offline, throws [NetworkFailure] so callers can roll
  /// back optimistic local state.
  Future<void> syncFavorite({
    required MediaType mediaType,
    required int mediaId,
    required bool favorite,
  }) async {
    if (mediaId <= 0) return;
    final session = await getActiveSession();
    if (session == null) return;

    if (!await _networkInfo.isConnected) {
      throw const NetworkFailure();
    }

    await _remoteDataSource.markFavorite(
      accountId: session.accountId,
      sessionId: session.sessionId,
      mediaType: mediaType,
      mediaId: mediaId,
      favorite: favorite,
    );
  }
}
