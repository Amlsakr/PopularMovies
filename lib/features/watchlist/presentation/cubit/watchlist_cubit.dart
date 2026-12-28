import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/entities/watchlist_media.dart';
import '../../domain/repositories/watchlist_repository.dart';
import 'watchlist_state.dart';

@lazySingleton
class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit(this._repository) : super(const WatchlistState());

  final WatchlistRepository _repository;

  int _moviesRequestToken = 0;
  int _tvShowsRequestToken = 0;
  int _sessionEpoch = 0;

  /// Loads both Movies and TV Shows watchlists (best-effort) so bookmark icons
  /// across Home, Search, and Details stay synced with TMDB.
  Future<void> syncAll({bool forceRefresh = false}) async {
    await Future.wait([
      loadTab(MediaType.movie, forceRefresh: forceRefresh),
      loadTab(MediaType.tv, forceRefresh: forceRefresh),
    ]);
  }

  Future<void> loadTab(
    MediaType mediaType, {
    bool forceRefresh = false,
  }) async {
    final isMovie = mediaType == MediaType.movie;
    final status = isMovie ? state.moviesStatus : state.tvShowsStatus;
    if (!forceRefresh &&
        (status == WatchlistStatus.loading ||
            status == WatchlistStatus.success)) {
      return;
    }

    final token = isMovie ? ++_moviesRequestToken : ++_tvShowsRequestToken;
    final hasLoadedItems = isMovie
        ? state.movies.isNotEmpty
        : state.tvShows.isNotEmpty;

    // Keep existing items visible during pull-to-refresh instead of blanking
    // the screen with shimmer placeholders.
    if (!hasLoadedItems || status == WatchlistStatus.failure) {
      if (isMovie) {
        emit(
          state.copyWith(
            moviesStatus: WatchlistStatus.loading,
            isLoadingMoreMovies: false,
            clearMoviesError: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            tvShowsStatus: WatchlistStatus.loading,
            isLoadingMoreTvShows: false,
            clearTvShowsError: true,
          ),
        );
      }
    }

    final result = await _repository.getWatchlist(
      mediaType: mediaType,
      page: 1,
    );
    if (isClosed) return;
    final currentToken = isMovie ? _moviesRequestToken : _tvShowsRequestToken;
    if (token != currentToken) return;

    switch (result) {
      case Success<PaginatedResult<WatchlistMedia>>(:final data):
        final updatedKeys = Set<WatchlistKey>.from(state.bookmarkedKeys)
          ..removeWhere((key) => key.$1 == mediaType)
          ..addAll(data.items.map((item) => item.key));

        if (isMovie) {
          emit(
            state.copyWith(
              moviesStatus: WatchlistStatus.success,
              movies: List<WatchlistMedia>.unmodifiable(data.items),
              moviesPage: data.page,
              moviesTotalPages: data.totalPages,
              moviesTotalResults: data.totalResults,
              isLoadingMoreMovies: false,
              bookmarkedKeys: Set<WatchlistKey>.unmodifiable(updatedKeys),
              clearMoviesError: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              tvShowsStatus: WatchlistStatus.success,
              tvShows: List<WatchlistMedia>.unmodifiable(data.items),
              tvShowsPage: data.page,
              tvShowsTotalPages: data.totalPages,
              tvShowsTotalResults: data.totalResults,
              isLoadingMoreTvShows: false,
              bookmarkedKeys: Set<WatchlistKey>.unmodifiable(updatedKeys),
              clearTvShowsError: true,
            ),
          );
        }
      case ResultError<PaginatedResult<WatchlistMedia>>(:final failure):
        if (hasLoadedItems && forceRefresh) {
          emit(
            state.copyWith(
              errorMessage: failure.message,
              errorNonce: state.errorNonce + 1,
            ),
          );
        } else if (isMovie) {
          emit(
            state.copyWith(
              moviesStatus: WatchlistStatus.failure,
              isLoadingMoreMovies: false,
              moviesErrorMessage: failure.message,
            ),
          );
        } else {
          emit(
            state.copyWith(
              tvShowsStatus: WatchlistStatus.failure,
              isLoadingMoreTvShows: false,
              tvShowsErrorMessage: failure.message,
            ),
          );
        }
    }
  }

  Future<void> selectMediaType(MediaType mediaType) async {
    if (mediaType == state.selectedMediaType &&
        state.activeStatus == WatchlistStatus.success) {
      return;
    }
    emit(
      state.copyWith(
        selectedMediaType: mediaType,
        scrollResetNonce: state.scrollResetNonce + 1,
      ),
    );
    await loadTab(mediaType);
  }

  Future<void> refreshActiveTab() =>
      loadTab(state.selectedMediaType, forceRefresh: true);

  Future<void> loadNextPage(MediaType mediaType) async {
    final isMovie = mediaType == MediaType.movie;
    final status = isMovie ? state.moviesStatus : state.tvShowsStatus;
    final isLoadingMore = isMovie
        ? state.isLoadingMoreMovies
        : state.isLoadingMoreTvShows;
    final hasMore = isMovie ? state.hasMoreMovies : state.hasMoreTvShows;

    if (status != WatchlistStatus.success || isLoadingMore || !hasMore) {
      return;
    }

    final nextPage = (isMovie ? state.moviesPage : state.tvShowsPage) + 1;
    final token = isMovie ? _moviesRequestToken : _tvShowsRequestToken;

    emit(
      isMovie
          ? state.copyWith(isLoadingMoreMovies: true)
          : state.copyWith(isLoadingMoreTvShows: true),
    );

    final result = await _repository.getWatchlist(
      mediaType: mediaType,
      page: nextPage,
    );
    if (isClosed) return;
    final currentToken = isMovie ? _moviesRequestToken : _tvShowsRequestToken;
    if (token != currentToken) return;

    switch (result) {
      case Success<PaginatedResult<WatchlistMedia>>(:final data):
        final existing = isMovie ? state.movies : state.tvShows;
        final merged = mergeUniqueById<WatchlistMedia>(
          existing,
          data.items,
          (item) => item.id,
        );
        final updatedKeys = Set<WatchlistKey>.from(state.bookmarkedKeys)
          ..addAll(data.items.map((item) => item.key));

        if (isMovie) {
          emit(
            state.copyWith(
              movies: List<WatchlistMedia>.unmodifiable(merged),
              moviesPage: data.page,
              moviesTotalPages: data.totalPages,
              moviesTotalResults: data.totalResults,
              isLoadingMoreMovies: false,
              bookmarkedKeys: Set<WatchlistKey>.unmodifiable(updatedKeys),
            ),
          );
        } else {
          emit(
            state.copyWith(
              tvShows: List<WatchlistMedia>.unmodifiable(merged),
              tvShowsPage: data.page,
              tvShowsTotalPages: data.totalPages,
              tvShowsTotalResults: data.totalResults,
              isLoadingMoreTvShows: false,
              bookmarkedKeys: Set<WatchlistKey>.unmodifiable(updatedKeys),
            ),
          );
        }
      case ResultError<PaginatedResult<WatchlistMedia>>(:final failure):
        emit(
          state.copyWith(
            isLoadingMoreMovies: isMovie ? false : state.isLoadingMoreMovies,
            isLoadingMoreTvShows: isMovie ? state.isLoadingMoreTvShows : false,
            paginationErrorMessage: failure.message,
            paginationErrorNonce: state.paginationErrorNonce + 1,
          ),
        );
    }
  }

  /// Optimistically toggles `(mediaType, mediaId)` in the watchlist.
  /// Rapid double-taps while the request is in flight are ignored to prevent
  /// duplicate or out-of-order requests. On failure, rolls back only the delta
  /// for this specific `(mediaType, mediaId)` key so concurrent toggles of
  /// other items are preserved.
  Future<void> toggleWatchlist({
    required MediaType mediaType,
    required int mediaId,
    WatchlistMedia? item,
  }) async {
    if (mediaId <= 0) return;
    final key = (mediaType, mediaId);
    if (state.inFlightKeys.contains(key)) return;

    final isMovie = mediaType == MediaType.movie;
    final wasBookmarked = state.bookmarkedKeys.contains(key);
    final willBeBookmarked = !wasBookmarked;
    final epoch = _sessionEpoch;

    // Remember the exact removed item (and its index) so rollback restores
    // only this item against whatever the latest state is.
    WatchlistMedia? removedItem;
    var removedIndex = -1;
    if (!willBeBookmarked) {
      final list = isMovie ? state.movies : state.tvShows;
      removedIndex = list.indexWhere((e) => e.id == mediaId);
      if (removedIndex >= 0) {
        removedItem = list[removedIndex];
      }
    }

    final nextInFlight = Set<WatchlistKey>.from(state.inFlightKeys)..add(key);
    final appliedState = _applyToggleDelta(
      current: state,
      mediaType: mediaType,
      mediaId: mediaId,
      bookmarked: willBeBookmarked,
      itemToAdd: item,
      insertIndex: 0,
    );

    emit(
      appliedState.copyWith(
        inFlightKeys: Set<WatchlistKey>.unmodifiable(nextInFlight),
      ),
    );

    final result = await _repository.setWatchlist(
      mediaType: mediaType,
      mediaId: mediaId,
      watchlist: willBeBookmarked,
    );
    if (isClosed || epoch != _sessionEpoch) return;

    final doneInFlight = Set<WatchlistKey>.from(state.inFlightKeys)
      ..remove(key);

    switch (result) {
      case Success<void>():
        emit(
          state.copyWith(
            inFlightKeys: Set<WatchlistKey>.unmodifiable(doneInFlight),
            feedbackType: willBeBookmarked
                ? WatchlistFeedbackType.added
                : WatchlistFeedbackType.removed,
            feedbackNonce: state.feedbackNonce + 1,
          ),
        );
      case ResultError<void>(:final failure):
        final revertedState = _applyToggleDelta(
          current: state,
          mediaType: mediaType,
          mediaId: mediaId,
          bookmarked: wasBookmarked,
          itemToAdd: wasBookmarked ? (removedItem ?? item) : null,
          insertIndex: removedIndex >= 0 ? removedIndex : 0,
        );
        emit(
          revertedState.copyWith(
            inFlightKeys: Set<WatchlistKey>.unmodifiable(doneInFlight),
            errorMessage: failure.message,
            errorNonce: state.errorNonce + 1,
          ),
        );
    }
  }

  WatchlistState _applyToggleDelta({
    required WatchlistState current,
    required MediaType mediaType,
    required int mediaId,
    required bool bookmarked,
    required WatchlistMedia? itemToAdd,
    required int insertIndex,
  }) {
    final isMovie = mediaType == MediaType.movie;
    final key = (mediaType, mediaId);
    final nextKeys = Set<WatchlistKey>.from(current.bookmarkedKeys);
    var nextMovies = current.movies;
    var nextTvShows = current.tvShows;
    var nextMoviesTotal = current.moviesTotalResults;
    var nextTvTotal = current.tvShowsTotalResults;

    if (bookmarked) {
      nextKeys.add(key);
      if (itemToAdd != null) {
        if (isMovie && !current.movies.any((m) => m.id == mediaId)) {
          final mutable = List<WatchlistMedia>.from(current.movies);
          final clampedIndex = insertIndex.clamp(0, mutable.length);
          mutable.insert(clampedIndex, itemToAdd);
          nextMovies = List<WatchlistMedia>.unmodifiable(mutable);
          nextMoviesTotal = current.moviesTotalResults + 1;
        } else if (!isMovie && !current.tvShows.any((s) => s.id == mediaId)) {
          final mutable = List<WatchlistMedia>.from(current.tvShows);
          final clampedIndex = insertIndex.clamp(0, mutable.length);
          mutable.insert(clampedIndex, itemToAdd);
          nextTvShows = List<WatchlistMedia>.unmodifiable(mutable);
          nextTvTotal = current.tvShowsTotalResults + 1;
        }
      }
    } else {
      nextKeys.remove(key);
      if (isMovie) {
        final filtered = current.movies
            .where((m) => m.id != mediaId)
            .toList(growable: false);
        if (filtered.length != current.movies.length) {
          nextMovies = filtered;
          nextMoviesTotal = current.moviesTotalResults > 0
              ? current.moviesTotalResults - 1
              : 0;
        }
      } else {
        final filtered = current.tvShows
            .where((s) => s.id != mediaId)
            .toList(growable: false);
        if (filtered.length != current.tvShows.length) {
          nextTvShows = filtered;
          nextTvTotal = current.tvShowsTotalResults > 0
              ? current.tvShowsTotalResults - 1
              : 0;
        }
      }
    }

    return current.copyWith(
      bookmarkedKeys: Set<WatchlistKey>.unmodifiable(nextKeys),
      movies: nextMovies,
      tvShows: nextTvShows,
      moviesTotalResults: nextMoviesTotal,
      tvShowsTotalResults: nextTvTotal,
    );
  }

  /// Clears all cached watchlist state (e.g., on logout or session expiry).
  void clear() {
    ++_sessionEpoch;
    ++_moviesRequestToken;
    ++_tvShowsRequestToken;
    emit(const WatchlistState());
  }
}
