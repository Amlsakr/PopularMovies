import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/repositories/search_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

@injectable
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository)
    : _debounceDuration = AppConstants.searchDebounceDuration,
      super(const SearchState()) {
    _registerHandlers();
  }

  @visibleForTesting
  SearchBloc.withDebounce(
    this._repository, {
    Duration debounceDuration = Duration.zero,
  }) : _debounceDuration = debounceDuration,
       super(const SearchState()) {
    _registerHandlers();
  }

  final SearchRepository _repository;
  final Duration _debounceDuration;

  Timer? _debounceTimer;
  StreamSubscription<void>? _favoritesSubscription;
  int _requestToken = 0;
  String _lastExecutedNormalizedQuery = '';
  final Set<(SearchMediaType, int)> _inFlightFavoriteKeys =
      <(SearchMediaType, int)>{};

  void _registerHandlers() {
    on<SearchStarted>(_onStarted);
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchDebouncedQueryTriggered>(_onDebouncedQueryTriggered);
    on<SearchSubmitted>(_onSubmitted);
    on<SearchMediaTypeChanged>(_onMediaTypeChanged);
    on<SearchYearChanged>(_onYearChanged);
    on<SearchFiltersReset>(_onFiltersReset);
    on<SearchNextPageRequested>(_onNextPageRequested);
    on<SearchRefreshed>(_onRefreshed);
    on<SearchFavoriteToggled>(_onFavoriteToggled);
    on<SearchFavoritesSynced>(_onFavoritesSynced);

    _favoritesSubscription = _repository.watchFavoritesChanges().listen((_) {
      if (!isClosed) {
        add(const SearchFavoritesSynced());
      }
    });
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _favoritesSubscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    final favoriteMovies = _repository.getFavoriteIds(SearchMediaType.movie);
    final favoriteTvShows = _repository.getFavoriteIds(SearchMediaType.tv);

    await _executeFirstPageLoad(
      emit,
      query: event.initialQuery,
      mediaType: state.selectedMediaType,
      year: state.selectedYear,
      favoriteMovieIds: favoriteMovies,
      favoriteTvShowIds: favoriteTvShows,
      resetScroll: false,
    );
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();

    if (event.query != state.query) {
      emit(state.copyWith(query: event.query));
    }

    final normalized = event.query.trim();
    if (normalized == _lastExecutedNormalizedQuery &&
        (state.status == SearchStatus.success ||
            state.status == SearchStatus.loading)) {
      return;
    }

    if (_debounceDuration == Duration.zero) {
      await _executeFirstPageLoad(
        emit,
        query: event.query,
        mediaType: state.selectedMediaType,
        year: state.selectedYear,
        resetScroll: true,
      );
      return;
    }

    _debounceTimer = Timer(_debounceDuration, () {
      if (!isClosed) {
        add(SearchDebouncedQueryTriggered(event.query));
      }
    });
  }

  Future<void> _onDebouncedQueryTriggered(
    SearchDebouncedQueryTriggered event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query != state.query) return;
    await _executeFirstPageLoad(
      emit,
      query: event.query,
      mediaType: state.selectedMediaType,
      year: state.selectedYear,
      resetScroll: true,
    );
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    final normalized = event.query.trim();
    if (normalized == _lastExecutedNormalizedQuery &&
        state.status == SearchStatus.success &&
        event.query == state.query) {
      return;
    }

    await _executeFirstPageLoad(
      emit,
      query: event.query,
      mediaType: state.selectedMediaType,
      year: state.selectedYear,
      resetScroll: true,
    );
  }

  Future<void> _onMediaTypeChanged(
    SearchMediaTypeChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.mediaType == state.selectedMediaType &&
        state.status == SearchStatus.success) {
      return;
    }

    _debounceTimer?.cancel();
    await _executeFirstPageLoad(
      emit,
      query: state.query,
      mediaType: event.mediaType,
      year: state.selectedYear,
      resetScroll: true,
    );
  }

  Future<void> _onYearChanged(
    SearchYearChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.year == state.selectedYear &&
        state.status == SearchStatus.success) {
      return;
    }

    _debounceTimer?.cancel();
    await _executeFirstPageLoad(
      emit,
      query: state.query,
      mediaType: state.selectedMediaType,
      year: event.year,
      resetScroll: true,
    );
  }

  Future<void> _onFiltersReset(
    SearchFiltersReset event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    final nextInputResetNonce = state.inputResetNonce + 1;

    if (!state.hasActiveFilters && state.status == SearchStatus.success) {
      if (state.query.isNotEmpty) {
        emit(
          state.copyWith(
            query: '',
            inputResetNonce: nextInputResetNonce,
          ),
        );
      }
      return;
    }

    await _executeFirstPageLoad(
      emit,
      query: '',
      mediaType: SearchMediaType.movie,
      year: null,
      resetScroll: true,
      inputResetNonce: nextInputResetNonce,
    );
  }

  Future<void> _onRefreshed(
    SearchRefreshed event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    await _executeFirstPageLoad(
      emit,
      query: state.query,
      mediaType: state.selectedMediaType,
      year: state.selectedYear,
      resetScroll: false,
    );
  }

  Future<void> _executeFirstPageLoad(
    Emitter<SearchState> emit, {
    required String query,
    required SearchMediaType mediaType,
    required int? year,
    required bool resetScroll,
    Set<int>? favoriteMovieIds,
    Set<int>? favoriteTvShowIds,
    int? inputResetNonce,
  }) async {
    final requestToken = ++_requestToken;
    _lastExecutedNormalizedQuery = query.trim();

    emit(
      state.copyWith(
        query: query,
        selectedMediaType: mediaType,
        selectedYear: year,
        clearSelectedYear: year == null,
        status: SearchStatus.loading,
        results: const [],
        page: 1,
        totalResults: 0,
        hasMore: false,
        isLoadingMore: false,
        clearError: true,
        clearPaginationError: true,
        favoriteMovieIds: favoriteMovieIds ?? state.favoriteMovieIds,
        favoriteTvShowIds: favoriteTvShowIds ?? state.favoriteTvShowIds,
        scrollResetNonce: resetScroll
            ? state.scrollResetNonce + 1
            : state.scrollResetNonce,
        inputResetNonce: inputResetNonce ?? state.inputResetNonce,
      ),
    );

    final result = await _repository.searchMedia(
      query: query,
      mediaType: mediaType,
      year: year,
      page: 1,
    );

    if (requestToken != _requestToken) return;

    emit(
      result.when(
        success: (page) => state.copyWith(
          status: SearchStatus.success,
          results: page.items,
          page: page.page,
          totalResults: page.totalResults,
          hasMore: page.hasMore,
          isLoadingMore: false,
          clearError: true,
        ),
        error: (failure) => state.copyWith(
          status: SearchStatus.failure,
          errorMessage: failure.message,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onNextPageRequested(
    SearchNextPageRequested event,
    Emitter<SearchState> emit,
  ) async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        state.status != SearchStatus.success) {
      return;
    }

    final requestToken = _requestToken;
    final requestedQuery = state.query;
    final requestedMediaType = state.selectedMediaType;
    final requestedYear = state.selectedYear;

    emit(state.copyWith(isLoadingMore: true, clearPaginationError: true));

    final result = await _repository.searchMedia(
      query: requestedQuery,
      mediaType: requestedMediaType,
      year: requestedYear,
      page: state.page + 1,
    );

    if (requestToken != _requestToken ||
        state.selectedMediaType != requestedMediaType ||
        state.selectedYear != requestedYear ||
        state.query.trim() != requestedQuery.trim()) {
      return;
    }

    emit(
      result.when(
        success: (page) => state.copyWith(
          results: mergeUniqueById(
            state.results,
            page.items,
            (item) => item.id,
          ),
          page: page.page,
          totalResults: page.totalResults,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
        error: (failure) => state.copyWith(
          isLoadingMore: false,
          paginationErrorMessage: failure.message,
          paginationErrorNonce: state.paginationErrorNonce + 1,
        ),
      ),
    );
  }

  Future<void> _onFavoriteToggled(
    SearchFavoriteToggled event,
    Emitter<SearchState> emit,
  ) async {
    final id = event.item.id;
    if (id <= 0) return;

    final mediaType = event.item.mediaType;
    final key = (mediaType, id);
    if (!_inFlightFavoriteKeys.add(key)) return;
    final previousIds = switch (mediaType) {
      SearchMediaType.movie => state.favoriteMovieIds,
      SearchMediaType.tv => state.favoriteTvShowIds,
    };
    final shouldAdd = !previousIds.contains(id);
    final updated = toggleIdInSet(previousIds, id, add: shouldAdd);

    void emitIds(Set<int> ids) {
      switch (mediaType) {
        case SearchMediaType.movie:
          emit(state.copyWith(favoriteMovieIds: ids));
        case SearchMediaType.tv:
          emit(state.copyWith(favoriteTvShowIds: ids));
      }
    }

    emitIds(updated);

    try {
      if (shouldAdd) {
        await _repository.saveFavoriteItem(event.item);
      } else {
        await _repository.removeFavoriteItem(mediaType, id);
      }
    } catch (error) {
      final errorMessage = error is Failure
          ? error.message
          : AppString.unknownError;
      switch (mediaType) {
        case SearchMediaType.movie:
          emit(
            state.copyWith(
              favoriteMovieIds: toggleIdInSet(
                state.favoriteMovieIds,
                id,
                add: !shouldAdd,
              ),
              paginationErrorMessage: errorMessage,
              paginationErrorNonce: state.paginationErrorNonce + 1,
            ),
          );
        case SearchMediaType.tv:
          emit(
            state.copyWith(
              favoriteTvShowIds: toggleIdInSet(
                state.favoriteTvShowIds,
                id,
                add: !shouldAdd,
              ),
              paginationErrorMessage: errorMessage,
              paginationErrorNonce: state.paginationErrorNonce + 1,
            ),
          );
      }
    } finally {
      _inFlightFavoriteKeys.remove(key);
    }
  }

  void _onFavoritesSynced(
    SearchFavoritesSynced event,
    Emitter<SearchState> emit,
  ) {
    final favoriteMovies = _repository.getFavoriteIds(SearchMediaType.movie);
    final favoriteTvShows = _repository.getFavoriteIds(SearchMediaType.tv);
    final hydratedResults = _repository.hydrateCachedMetadata(state.results);

    emit(
      state.copyWith(
        favoriteMovieIds: favoriteMovies,
        favoriteTvShowIds: favoriteTvShows,
        results: hydratedResults,
      ),
    );
  }
}
