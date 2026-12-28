import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart' as pagination;

import 'media_details_state.dart';

/// Shared load, pull-to-refresh, favorite-toggle, and stale-response handling
/// for media details blocs.
mixin MediaDetailsLoaderMixin<E, T, S extends MediaDetailsState<T, S>>
    on Bloc<E, S> {
  int _requestToken = 0;

  Future<Result<T>> fetchDetails(int id, {required bool forceRefresh});

  Set<int> readFavoriteIds();

  Future<void> saveFavoriteIds(Set<int> ids);

  String? get invalidIdErrorMessage => null;

  /// Optional hook for subclasses to populate extra state fields (such as
  /// watchlist status) right before emitting the loading state in
  /// [handleStarted].
  S onBeforeLoad(S state, int id) => state;

  /// Optional hook for subclasses to reset extra state fields when an invalid
  /// ID (`<= 0`) is passed to [handleStarted].
  S onInvalidId(S state) => state;

  /// Serializes matching events sequentially without requiring an extra
  /// transformer dependency.
  static EventTransformer<Event> sequential<Event>() =>
      pagination.sequentialEventTransformer<Event>();

  /// Returns an unmodifiable copy of [current] with [id] added or removed.
  static Set<int> toggleIdInSet(
    Set<int> current,
    int id, {
    required bool add,
  }) => pagination.toggleIdInSet(current, id, add: add);

  Future<void> handleStarted(int id, Emitter<S> emit) async {
    if (id <= 0) {
      ++_requestToken;
      final errorMsg = invalidIdErrorMessage;
      emit(
        onInvalidId(
          state.copyWithCore(
            mediaId: id,
            status: MediaDetailsLoadStatus.failure,
            isFavorite: false,
            isRefreshing: false,
            errorMessage: errorMsg,
            clearError: errorMsg == null,
            clearRefreshError: true,
            clearDetails: true,
          ),
        ),
      );
      return;
    }

    final isFavorite = readFavoriteIds().contains(id);
    final isNewMedia = state.mediaId != id;

    await loadDetails(
      emit,
      id: id,
      isFavorite: isFavorite,
      forceRefresh: false,
      clearDetails: isNewMedia,
      applyBeforeLoad: true,
    );
  }

  Future<void> handleRefreshed(Emitter<S> emit) async {
    final id = state.mediaId;
    if (id <= 0) return;

    // If details are not loaded yet (e.g. tapping Retry on the error view),
    // perform a full loading cycle with the shimmer skeleton.
    if (state.details == null) {
      await loadDetails(
        emit,
        id: id,
        isFavorite: state.isFavorite,
        forceRefresh: true,
        clearDetails: false,
      );
      return;
    }

    // Pull-to-refresh while content is already visible: keep status/details
    // intact so RefreshIndicator stays mounted and scroll offset is preserved.
    if (state.isRefreshing) return;

    final requestToken = ++_requestToken;
    emit(state.copyWithCore(isRefreshing: true, clearRefreshError: true));

    final result = await fetchDetails(id, forceRefresh: true);

    if (requestToken != _requestToken || state.mediaId != id) {
      return;
    }

    emit(
      result.when(
        success: (details) => onBeforeLoad(
          state.copyWithCore(
            status: MediaDetailsLoadStatus.success,
            details: details,
            isFavorite: readFavoriteIds().contains(id),
            isRefreshing: false,
            clearError: true,
            clearRefreshError: true,
          ),
          id,
        ),
        error: (failure) => state.copyWithCore(
          isRefreshing: false,
          refreshErrorMessage: failure.message,
          refreshErrorNonce: state.refreshErrorNonce + 1,
        ),
      ),
    );
  }

  Future<void> loadDetails(
    Emitter<S> emit, {
    required int id,
    required bool isFavorite,
    required bool forceRefresh,
    required bool clearDetails,
    bool applyBeforeLoad = false,
  }) async {
    final requestToken = ++_requestToken;

    final loadingState = state.copyWithCore(
      mediaId: id,
      status: MediaDetailsLoadStatus.loading,
      isFavorite: isFavorite,
      isRefreshing: false,
      clearError: true,
      clearRefreshError: true,
      clearDetails: clearDetails,
    );
    emit(applyBeforeLoad ? onBeforeLoad(loadingState, id) : loadingState);

    final result = await fetchDetails(id, forceRefresh: forceRefresh);

    if (requestToken != _requestToken || state.mediaId != id) {
      return;
    }

    emit(
      result.when(
        success: (details) => state.copyWithCore(
          status: MediaDetailsLoadStatus.success,
          details: details,
          isRefreshing: false,
          clearError: true,
        ),
        error: (failure) => state.copyWithCore(
          status: MediaDetailsLoadStatus.failure,
          isRefreshing: false,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> handleOptimisticIdToggle({
    required Emitter<S> emit,
    required bool isCurrentlyEnabled,
    required S Function(bool nextValue) buildState,
    required Set<int> Function() readIds,
    required Future<void> Function(Set<int> ids) saveIds,
  }) async {
    final currentId = state.mediaId;
    if (currentId <= 0) return;

    final nextValue = !isCurrentlyEnabled;
    emit(buildState(nextValue));

    try {
      final updated = toggleIdInSet(readIds(), currentId, add: nextValue);
      await saveIds(updated);
    } catch (_) {
      if (state.mediaId == currentId) {
        emit(buildState(isCurrentlyEnabled));
      }
    }
  }

  Future<void> persistFavoriteToggle(
    int id, {
    required bool isFavorite,
    T? details,
  }) async {
    final updated = toggleIdInSet(readFavoriteIds(), id, add: isFavorite);
    await saveFavoriteIds(updated);
  }

  Future<void> handleFavoriteToggled(Emitter<S> emit) async {
    final currentId = state.mediaId;
    if (currentId <= 0) return;

    final previousValue = state.isFavorite;
    final nextValue = !previousValue;
    emit(state.copyWithCore(isFavorite: nextValue));

    try {
      await persistFavoriteToggle(
        currentId,
        isFavorite: nextValue,
        details: state.details,
      );
    } catch (error) {
      if (state.mediaId == currentId) {
        emit(
          state.copyWithCore(
            isFavorite: previousValue,
            refreshErrorMessage: error is Failure
                ? error.message
                : AppString.unknownError,
            refreshErrorNonce: state.refreshErrorNonce + 1,
          ),
        );
      }
    }
  }
}
