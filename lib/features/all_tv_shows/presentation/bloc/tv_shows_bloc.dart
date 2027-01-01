import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/entities/tv_show_category.dart';
import '../../domain/repositories/tv_shows_repository.dart';
import 'tv_shows_event.dart';
import 'tv_shows_state.dart';

final class _CategoryTabCache {
  const _CategoryTabCache({
    required this.shows,
    required this.page,
    required this.totalResults,
    required this.hasMore,
  });

  final List<TvShow> shows;
  final int page;
  final int totalResults;
  final bool hasMore;
}

@injectable
class TvShowsBloc extends Bloc<TvShowsEvent, TvShowsState> {
  TvShowsBloc(this._repository) : super(const TvShowsState()) {
    on<TvShowsStarted>(_onStarted);
    on<TvShowsCategoryChanged>(_onCategoryChanged);
    on<TvShowsNextPageRequested>(_onNextPageRequested);
    on<TvShowsRefreshed>(_onRefreshed);
    on<TvShowsFavoriteToggled>(_onFavoriteToggled);
    on<TvShowsFavoritesSynced>(_onFavoritesSynced);

    _favoritesSubscription = _repository.watchFavoritesChanges().listen((_) {
      if (!isClosed) {
        add(const TvShowsFavoritesSynced());
      }
    });
  }

  final TvShowsRepository _repository;
  final Map<TvShowCategory, _CategoryTabCache> _tabCache = {};
  StreamSubscription<void>? _favoritesSubscription;
  int _requestToken = 0;
  final Set<int> _inFlightFavoriteTvIds = <int>{};

  @override
  Future<void> close() async {
    await _favoritesSubscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    TvShowsStarted event,
    Emitter<TvShowsState> emit,
  ) async {
    final favoriteIds = _repository.getFavoriteTvShowIds();
    await _loadFirstPage(
      emit,
      category: event.initialCategory,
      resetScroll: false,
      favoriteTvShowIds: favoriteIds,
    );
  }

  Future<void> _onCategoryChanged(
    TvShowsCategoryChanged event,
    Emitter<TvShowsState> emit,
  ) async {
    if (event.category == state.selectedCategory &&
        (state.status == TvShowsStatus.success ||
            state.status == TvShowsStatus.loading)) {
      return;
    }

    final cached = _tabCache[event.category];
    if (cached != null) {
      ++_requestToken;
      emit(
        state.copyWith(
          selectedCategory: event.category,
          status: TvShowsStatus.success,
          shows: cached.shows,
          page: cached.page,
          totalResults: cached.totalResults,
          hasMore: cached.hasMore,
          isLoadingMore: false,
          clearError: true,
          clearPaginationError: true,
          scrollResetNonce: state.scrollResetNonce + 1,
        ),
      );
      return;
    }

    await _loadFirstPage(emit, category: event.category, resetScroll: true);
  }

  Future<void> _onRefreshed(
    TvShowsRefreshed event,
    Emitter<TvShowsState> emit,
  ) async {
    _tabCache.clear();
    await _loadFirstPage(
      emit,
      category: state.selectedCategory,
      resetScroll: false,
    );
  }

  Future<void> _loadFirstPage(
    Emitter<TvShowsState> emit, {
    required TvShowCategory category,
    required bool resetScroll,
    Set<int>? favoriteTvShowIds,
  }) async {
    final requestToken = ++_requestToken;

    emit(
      state.copyWith(
        selectedCategory: category,
        status: TvShowsStatus.loading,
        shows: const [],
        page: 1,
        totalResults: 0,
        hasMore: false,
        isLoadingMore: false,
        clearError: true,
        clearPaginationError: true,
        scrollResetNonce: resetScroll
            ? state.scrollResetNonce + 1
            : state.scrollResetNonce,
        favoriteTvShowIds: favoriteTvShowIds ?? state.favoriteTvShowIds,
      ),
    );

    final result = await _repository.getTvShows(category: category, page: 1);

    if (requestToken != _requestToken || state.selectedCategory != category) {
      return;
    }

    emit(
      result.when(
        success: (page) {
          _tabCache[category] = _CategoryTabCache(
            shows: page.items,
            page: page.page,
            totalResults: page.totalResults,
            hasMore: page.hasMore,
          );
          return state.copyWith(
            status: TvShowsStatus.success,
            shows: page.items,
            page: page.page,
            totalResults: page.totalResults,
            hasMore: page.hasMore,
            isLoadingMore: false,
            clearError: true,
          );
        },
        error: (failure) => state.copyWith(
          status: TvShowsStatus.failure,
          errorMessage: failure.message,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onNextPageRequested(
    TvShowsNextPageRequested event,
    Emitter<TvShowsState> emit,
  ) async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        state.status != TvShowsStatus.success) {
      return;
    }

    final requestToken = _requestToken;
    final requestedCategory = state.selectedCategory;

    emit(state.copyWith(isLoadingMore: true, clearPaginationError: true));

    final result = await _repository.getTvShows(
      category: requestedCategory,
      page: state.page + 1,
    );

    if (requestToken != _requestToken ||
        state.selectedCategory != requestedCategory) {
      return;
    }

    emit(
      result.when(
        success: (page) {
          final merged = mergeUniqueById(state.shows, page.items, (s) => s.id);
          _tabCache[requestedCategory] = _CategoryTabCache(
            shows: merged,
            page: page.page,
            totalResults: page.totalResults,
            hasMore: page.hasMore,
          );
          return state.copyWith(
            shows: merged,
            page: page.page,
            totalResults: page.totalResults,
            hasMore: page.hasMore,
            isLoadingMore: false,
          );
        },
        error: (failure) => state.copyWith(
          isLoadingMore: false,
          paginationErrorMessage: failure.message,
          paginationErrorNonce: state.paginationErrorNonce + 1,
        ),
      ),
    );
  }

  Future<void> _onFavoriteToggled(
    TvShowsFavoriteToggled event,
    Emitter<TvShowsState> emit,
  ) async {
    final id = event.tvShowId;
    if (id <= 0) return;
    if (!_inFlightFavoriteTvIds.add(id)) return;

    final previousIds = state.favoriteTvShowIds;
    final shouldAdd = !previousIds.contains(id);
    final updated = toggleIdInSet(previousIds, id, add: shouldAdd);

    emit(state.copyWith(favoriteTvShowIds: updated));

    try {
      if (shouldAdd) {
        final match = state.shows.where((s) => s.id == id).firstOrNull;
        if (match != null) {
          await _repository.saveFavoriteTvShow(match);
        } else {
          await _repository.saveFavoriteTvShowIds(updated);
        }
      } else {
        await _repository.removeFavoriteTvShow(id);
      }
    } catch (error) {
      final rolledBack = toggleIdInSet(
        state.favoriteTvShowIds,
        id,
        add: !shouldAdd,
      );
      emit(
        state.copyWith(
          favoriteTvShowIds: rolledBack,
          paginationErrorMessage: error is Failure
              ? error.message
              : AppString.unknownError,
          paginationErrorNonce: state.paginationErrorNonce + 1,
        ),
      );
    } finally {
      _inFlightFavoriteTvIds.remove(id);
    }
  }

  void _onFavoritesSynced(
    TvShowsFavoritesSynced event,
    Emitter<TvShowsState> emit,
  ) {
    final favoriteIds = _repository.getFavoriteTvShowIds();
    emit(state.copyWith(favoriteTvShowIds: favoriteIds));
  }
}
