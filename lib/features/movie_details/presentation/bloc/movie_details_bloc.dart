import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../domain/repositories/movie_details_repository.dart';
import 'movie_details_event.dart';
import 'movie_details_state.dart';

@injectable
class MovieDetailsBloc extends Bloc<MovieDetailsEvent, MovieDetailsState> {
  MovieDetailsBloc(this._repository) : super(const MovieDetailsState()) {
    on<MovieDetailsStarted>(_onStarted);
    on<MovieDetailsRefreshed>(_onRefreshed);
    on<MovieDetailsFavoriteToggled>(_onFavoriteToggled);
  }

  final MovieDetailsRepository _repository;
  int _requestToken = 0;

  Future<void> _onStarted(
    MovieDetailsStarted event,
    Emitter<MovieDetailsState> emit,
  ) async {
    if (event.movieId <= 0) {
      ++_requestToken;
      emit(
        state.copyWith(
          movieId: event.movieId,
          status: MovieDetailsLoadStatus.failure,
          isFavorite: false,
          isRefreshing: false,
          errorMessage: AppString.failedToLoadMovieDetails,
          clearRefreshError: true,
          clearDetails: true,
        ),
      );
      return;
    }

    final favoriteIds = _repository.getFavoriteMovieIds();
    final isFavorite = favoriteIds.contains(event.movieId);
    final isNewMovie = state.movieId != event.movieId;

    await _loadDetails(
      emit,
      movieId: event.movieId,
      isFavorite: isFavorite,
      forceRefresh: false,
      clearDetails: isNewMovie,
    );
  }

  Future<void> _onRefreshed(
    MovieDetailsRefreshed event,
    Emitter<MovieDetailsState> emit,
  ) async {
    final movieId = state.movieId;
    if (movieId <= 0) return;

    // If details are not loaded yet (e.g. tapping Retry on the error view),
    // perform a full loading cycle with the shimmer skeleton.
    if (state.details == null) {
      await _loadDetails(
        emit,
        movieId: movieId,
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
    emit(state.copyWith(isRefreshing: true, clearRefreshError: true));

    final result = await _repository.getMovieDetails(
      movieId,
      forceRefresh: true,
    );

    if (requestToken != _requestToken || state.movieId != movieId) {
      return;
    }

    emit(
      result.when(
        success: (details) => state.copyWith(
          status: MovieDetailsLoadStatus.success,
          details: details,
          isRefreshing: false,
          clearError: true,
          clearRefreshError: true,
        ),
        error: (failure) => state.copyWith(
          isRefreshing: false,
          refreshErrorMessage: failure.message,
          refreshErrorNonce: state.refreshErrorNonce + 1,
        ),
      ),
    );
  }

  Future<void> _loadDetails(
    Emitter<MovieDetailsState> emit, {
    required int movieId,
    required bool isFavorite,
    required bool forceRefresh,
    required bool clearDetails,
  }) async {
    final requestToken = ++_requestToken;

    emit(
      state.copyWith(
        movieId: movieId,
        status: MovieDetailsLoadStatus.loading,
        isFavorite: isFavorite,
        isRefreshing: false,
        clearError: true,
        clearRefreshError: true,
        clearDetails: clearDetails,
      ),
    );

    final result = await _repository.getMovieDetails(
      movieId,
      forceRefresh: forceRefresh,
    );

    if (requestToken != _requestToken || state.movieId != movieId) {
      return;
    }

    emit(
      result.when(
        success: (details) => state.copyWith(
          status: MovieDetailsLoadStatus.success,
          details: details,
          isRefreshing: false,
          clearError: true,
        ),
        error: (failure) => state.copyWith(
          status: MovieDetailsLoadStatus.failure,
          isRefreshing: false,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onFavoriteToggled(
    MovieDetailsFavoriteToggled event,
    Emitter<MovieDetailsState> emit,
  ) async {
    final currentMovieId = state.movieId;
    if (currentMovieId <= 0) return;

    final nextFavorite = !state.isFavorite;
    emit(state.copyWith(isFavorite: nextFavorite));

    final updated = Set<int>.from(_repository.getFavoriteMovieIds());
    if (nextFavorite) {
      updated.add(currentMovieId);
    } else {
      updated.remove(currentMovieId);
    }
    await _repository.saveFavoriteMovieIds(Set<int>.unmodifiable(updated));
  }
}
