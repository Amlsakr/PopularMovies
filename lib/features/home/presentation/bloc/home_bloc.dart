import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/repositories/home_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._homeRepository) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeCategoryChanged>(_onCategoryChanged);
    on<HomeNextMoviesPageRequested>(_onNextMoviesPageRequested);
    on<HomeNextTvShowsPageRequested>(_onNextTvShowsPageRequested);
    on<HomeGenreSelected>(_onGenreSelected);
    on<HomeFavoriteToggled>(_onFavoriteToggled);
    on<HomeTvShowFavoriteToggled>(_onTvShowFavoriteToggled);
    on<HomeFavoritesSynced>(_onFavoritesSynced);
    on<HomeRefreshed>(_onRefreshed);

    _favoritesSubscription = _homeRepository.watchFavoritesChanges().listen((
      _,
    ) {
      if (!isClosed) {
        add(const HomeFavoritesSynced());
      }
    });
  }

  final HomeRepository _homeRepository;
  StreamSubscription<void>? _favoritesSubscription;
  int _moviesRequestToken = 0;
  int _refreshToken = 0;
  final Set<int> _inFlightFavoriteMovieIds = <int>{};
  final Set<int> _inFlightFavoriteTvShowIds = <int>{};

  @override
  Future<void> close() async {
    await _favoritesSubscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    final savedFavorites = _homeRepository.getFavoriteMovieIds();
    final savedTvFavorites = _homeRepository.getFavoriteTvShowIds();
    await _loadInitialData(
      emit,
      initialFavoriteIds: savedFavorites,
      initialFavoriteTvShowIds: savedTvFavorites,
    );
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    await _loadInitialData(emit, isRefresh: true);
  }

  Future<void> _loadInitialData(
    Emitter<HomeState> emit, {
    bool isRefresh = false,
    Set<int>? initialFavoriteIds,
    Set<int>? initialFavoriteTvShowIds,
  }) async {
    final refreshToken = ++_refreshToken;
    final moviesToken = ++_moviesRequestToken;
    final keepMoviesOnError = isRefresh && state.movies.isNotEmpty;
    final keepTvShowsOnError = isRefresh && state.tvShows.isNotEmpty;

    emit(
      state.copyWith(
        isRefreshing: isRefresh,
        moviesStatus: keepMoviesOnError
            ? HomeLoadStatus.success
            : HomeLoadStatus.loading,
        tvShowsStatus: keepTvShowsOnError
            ? HomeLoadStatus.success
            : HomeLoadStatus.loading,
        favoriteMovieIds: initialFavoriteIds ?? state.favoriteMovieIds,
        favoriteTvShowIds: initialFavoriteTvShowIds ?? state.favoriteTvShowIds,
        clearMoviesError: true,
        clearTvShowsError: true,
        clearPaginationError: true,
      ),
    );

    final genresFuture = _homeRepository.getMovieGenres();
    final moviesFuture = _homeRepository.getMovies(
      category: state.selectedCategory,
      page: 1,
    );
    final tvShowsFuture = _homeRepository.getPopularTvShows(page: 1);

    final genresResult = await genresFuture;
    final moviesResult = await moviesFuture;
    final tvShowsResult = await tvShowsFuture;
    if (refreshToken != _refreshToken) return;

    String? refreshErrorMessage;
    var nextState = state.copyWith(
      genres: genresResult.valueOrNull ?? state.genres,
      isRefreshing: false,
    );

    if (moviesToken == _moviesRequestToken) {
      nextState = moviesResult.when(
        success: (page) => nextState.copyWith(
          moviesStatus: HomeLoadStatus.success,
          movies: page.items,
          moviesPage: page.page,
          hasMoreMovies: page.hasMore,
          isLoadingMoreMovies: false,
          clearMoviesError: true,
        ),
        error: (failure) {
          if (keepMoviesOnError) {
            refreshErrorMessage ??= failure.message;
            return nextState.copyWith(
              moviesStatus: HomeLoadStatus.success,
              isLoadingMoreMovies: false,
            );
          }
          return nextState.copyWith(
            moviesStatus: HomeLoadStatus.failure,
            moviesErrorMessage: failure.message,
            isLoadingMoreMovies: false,
          );
        },
      );
    }

    nextState = tvShowsResult.when(
      success: (page) => nextState.copyWith(
        tvShowsStatus: HomeLoadStatus.success,
        tvShows: page.items,
        tvShowsPage: page.page,
        hasMoreTvShows: page.hasMore,
        isLoadingMoreTvShows: false,
        clearTvShowsError: true,
      ),
      error: (failure) {
        if (keepTvShowsOnError) {
          refreshErrorMessage ??= failure.message;
          return nextState.copyWith(
            tvShowsStatus: HomeLoadStatus.success,
            isLoadingMoreTvShows: false,
          );
        }
        return nextState.copyWith(
          tvShowsStatus: HomeLoadStatus.failure,
          tvShowsErrorMessage: failure.message,
          isLoadingMoreTvShows: false,
        );
      },
    );

    if (refreshErrorMessage != null) {
      nextState = nextState.copyWith(
        paginationErrorMessage: refreshErrorMessage,
        paginationErrorNonce: nextState.paginationErrorNonce + 1,
      );
    }

    emit(nextState);
  }

  Future<void> _onCategoryChanged(
    HomeCategoryChanged event,
    Emitter<HomeState> emit,
  ) async {
    if (event.category == state.selectedCategory &&
        state.moviesStatus == HomeLoadStatus.success) {
      return;
    }

    final requestToken = ++_moviesRequestToken;

    emit(
      state.copyWith(
        selectedCategory: event.category,
        moviesStatus: HomeLoadStatus.loading,
        movies: const [],
        moviesPage: 1,
        hasMoreMovies: false,
        isLoadingMoreMovies: false,
        clearMoviesError: true,
      ),
    );

    final result = await _homeRepository.getMovies(
      category: event.category,
      page: 1,
    );

    if (requestToken != _moviesRequestToken ||
        state.selectedCategory != event.category) {
      return;
    }

    emit(
      result.when(
        success: (page) => state.copyWith(
          moviesStatus: HomeLoadStatus.success,
          movies: page.items,
          moviesPage: page.page,
          hasMoreMovies: page.hasMore,
          clearMoviesError: true,
        ),
        error: (failure) => state.copyWith(
          moviesStatus: HomeLoadStatus.failure,
          moviesErrorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onNextMoviesPageRequested(
    HomeNextMoviesPageRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isLoadingMoreMovies ||
        !state.hasMoreMovies ||
        state.moviesStatus != HomeLoadStatus.success) {
      return;
    }

    final requestToken = _moviesRequestToken;
    final requestedCategory = state.selectedCategory;

    emit(state.copyWith(isLoadingMoreMovies: true, clearPaginationError: true));

    final result = await _homeRepository.getMovies(
      category: requestedCategory,
      page: state.moviesPage + 1,
    );

    if (requestToken != _moviesRequestToken ||
        state.selectedCategory != requestedCategory) {
      return;
    }

    emit(
      result.when(
        success: (page) => state.copyWith(
          movies: mergeUniqueById(state.movies, page.items, (m) => m.id),
          moviesPage: page.page,
          hasMoreMovies: page.hasMore,
          isLoadingMoreMovies: false,
        ),
        error: (failure) => state.copyWith(
          isLoadingMoreMovies: false,
          paginationErrorMessage: failure.message,
          paginationErrorNonce: state.paginationErrorNonce + 1,
        ),
      ),
    );
  }

  Future<void> _onNextTvShowsPageRequested(
    HomeNextTvShowsPageRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isLoadingMoreTvShows ||
        !state.hasMoreTvShows ||
        state.tvShowsStatus != HomeLoadStatus.success) {
      return;
    }

    emit(
      state.copyWith(isLoadingMoreTvShows: true, clearPaginationError: true),
    );

    final refreshToken = _refreshToken;
    final result = await _homeRepository.getPopularTvShows(
      page: state.tvShowsPage + 1,
    );
    if (refreshToken != _refreshToken) return;

    emit(
      result.when(
        success: (page) => state.copyWith(
          tvShows: mergeUniqueById(state.tvShows, page.items, (s) => s.id),
          tvShowsPage: page.page,
          hasMoreTvShows: page.hasMore,
          isLoadingMoreTvShows: false,
        ),
        error: (failure) => state.copyWith(
          isLoadingMoreTvShows: false,
          paginationErrorMessage: failure.message,
          paginationErrorNonce: state.paginationErrorNonce + 1,
        ),
      ),
    );
  }

  void _onGenreSelected(HomeGenreSelected event, Emitter<HomeState> emit) {
    if (event.genreId == null) {
      emit(state.copyWith(clearSelectedGenre: true));
    } else {
      emit(state.copyWith(selectedGenreId: event.genreId));
    }
  }

  Future<void> _onFavoriteToggled(
    HomeFavoriteToggled event,
    Emitter<HomeState> emit,
  ) async {
    final movieId = event.movieId;
    if (movieId <= 0) return;
    if (!_inFlightFavoriteMovieIds.add(movieId)) return;

    final previous = state.favoriteMovieIds;
    final shouldAdd = !previous.contains(movieId);
    final immutable = toggleIdInSet(previous, movieId, add: shouldAdd);
    emit(state.copyWith(favoriteMovieIds: immutable));

    try {
      if (shouldAdd) {
        final match = state.movies.where((m) => m.id == movieId).firstOrNull;
        if (match != null) {
          await _homeRepository.saveFavoriteMovie(match);
        } else {
          await _homeRepository.saveFavoriteMovieIds(immutable);
        }
      } else {
        await _homeRepository.removeFavoriteMovie(movieId);
      }
    } catch (error) {
      final rolledBack = toggleIdInSet(
        state.favoriteMovieIds,
        movieId,
        add: !shouldAdd,
      );
      emit(
        state.copyWith(
          favoriteMovieIds: rolledBack,
          paginationErrorMessage: error is Failure
              ? error.message
              : AppString.unknownError,
          paginationErrorNonce: state.paginationErrorNonce + 1,
        ),
      );
    } finally {
      _inFlightFavoriteMovieIds.remove(movieId);
    }
  }

  Future<void> _onTvShowFavoriteToggled(
    HomeTvShowFavoriteToggled event,
    Emitter<HomeState> emit,
  ) async {
    final tvShowId = event.tvShowId;
    if (tvShowId <= 0) return;
    if (!_inFlightFavoriteTvShowIds.add(tvShowId)) return;

    final previous = state.favoriteTvShowIds;
    final shouldAdd = !previous.contains(tvShowId);
    final immutable = toggleIdInSet(previous, tvShowId, add: shouldAdd);
    emit(state.copyWith(favoriteTvShowIds: immutable));

    try {
      if (shouldAdd) {
        final match = state.tvShows.where((s) => s.id == tvShowId).firstOrNull;
        if (match != null) {
          await _homeRepository.saveFavoriteTvShow(match);
        } else {
          await _homeRepository.saveFavoriteTvShowIds(immutable);
        }
      } else {
        await _homeRepository.removeFavoriteTvShow(tvShowId);
      }
    } catch (error) {
      final rolledBack = toggleIdInSet(
        state.favoriteTvShowIds,
        tvShowId,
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
      _inFlightFavoriteTvShowIds.remove(tvShowId);
    }
  }

  void _onFavoritesSynced(HomeFavoritesSynced event, Emitter<HomeState> emit) {
    final savedFavorites = _homeRepository.getFavoriteMovieIds();
    final savedTvFavorites = _homeRepository.getFavoriteTvShowIds();
    emit(
      state.copyWith(
        favoriteMovieIds: savedFavorites,
        favoriteTvShowIds: savedTvFavorites,
      ),
    );
  }
}
