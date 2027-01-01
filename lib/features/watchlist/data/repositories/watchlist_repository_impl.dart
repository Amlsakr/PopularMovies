import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/network/tmdb_account_session_resolver.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/entities/watchlist_media.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasource/watchlist_remote_data_source.dart';
import '../mappers/watchlist_media_mappers.dart';

@LazySingleton(as: WatchlistRepository)
class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(
    this._remoteDataSource,
    this._genreRepository,
    this._networkInfo,
    SecureStorage secureStorage,
    AppPreferences appPreferences, [
    TmdbAccountSessionResolver? sessionResolver,
  ]) : _sessionResolver =
           sessionResolver ??
           TmdbAccountSessionResolver(secureStorage, appPreferences);

  final WatchlistRemoteDataSource _remoteDataSource;
  final GenreRepository _genreRepository;
  final NetworkInfo _networkInfo;
  final TmdbAccountSessionResolver _sessionResolver;

  @override
  Future<Result<PaginatedResult<WatchlistMedia>>> getWatchlist({
    required MediaType mediaType,
    int page = 1,
  }) {
    final normalizedPage = normalizePage(page);
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final session = await _sessionResolver.getActiveSession();
        if (session == null) {
          throw const AuthFailure();
        }

        final genreMap = await _genreRepository.resolveGenreMapBestEffort(
          mediaType,
        );

        if (mediaType == MediaType.movie) {
          final response = await _remoteDataSource.getWatchlistMovies(
            accountId: session.accountId,
            sessionId: session.sessionId,
            page: normalizedPage,
          );
          return _mapPaginatedWatchlist(
            response: response,
            normalizedPage: normalizedPage,
            isValid: (m) => (m.id ?? 0) > 0,
            mapItem: (m) => m.toWatchlistMedia(genreMap: genreMap),
          );
        } else {
          final response = await _remoteDataSource.getWatchlistTvShows(
            accountId: session.accountId,
            sessionId: session.sessionId,
            page: normalizedPage,
          );
          return _mapPaginatedWatchlist(
            response: response,
            normalizedPage: normalizedPage,
            isValid: (s) => (s.id ?? 0) > 0,
            mapItem: (s) => s.toWatchlistMedia(genreMap: genreMap),
          );
        }
      },
    );
  }

  PaginatedResult<WatchlistMedia> _mapPaginatedWatchlist<T>({
    required PaginatedResponseModel<T> response,
    required int normalizedPage,
    required bool Function(T model) isValid,
    required WatchlistMedia Function(T model) mapItem,
  }) {
    final items = response.results
        .where(isValid)
        .map(mapItem)
        .toList(growable: false);
    return PaginatedResult<WatchlistMedia>(
      page: response.page < 1 ? normalizedPage : response.page,
      totalPages: response.totalPages < 1 ? 1 : response.totalPages,
      totalResults: response.totalResults,
      items: items,
    );
  }

  @override
  Future<Result<void>> setWatchlist({
    required MediaType mediaType,
    required int mediaId,
    required bool watchlist,
  }) {
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        if (mediaId <= 0) return;
        final session = await _sessionResolver.getActiveSession();
        if (session == null) {
          throw const AuthFailure();
        }
        await _remoteDataSource.setWatchlist(
          accountId: session.accountId,
          sessionId: session.sessionId,
          mediaType: mediaType,
          mediaId: mediaId,
          watchlist: watchlist,
        );
      },
    );
  }
}
