import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';

import '../../domain/repositories/favorites_repository.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

@injectable
class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc(this._repository) : super(const FavoritesState()) {
    on<FavoritesStarted>(_onStarted);
    on<FavoritesMediaTypeChanged>(_onMediaTypeChanged);
    on<FavoritesRefreshed>(_onRefreshed);
    on<FavoritesItemRemoved>(_onItemRemoved);
    on<FavoritesItemRestored>(
      _onItemRestored,
      transformer: sequentialEventTransformer(),
    );
    on<FavoritesStorageChanged>(_onStorageChanged);
    on<FavoritesGuestMergeAccepted>(
      _onGuestMergeAccepted,
      transformer: sequentialEventTransformer(),
    );
    on<FavoritesGuestMergeDiscarded>(
      _onGuestMergeDiscarded,
      transformer: sequentialEventTransformer(),
    );

    _storageSubscription = _repository.watchFavorites().listen((_) {
      if (!isClosed) {
        add(const FavoritesStorageChanged());
      }
    });
  }

  final FavoritesRepository _repository;
  StreamSubscription<void>? _storageSubscription;
  int _hydrationToken = 0;
  final Set<(MediaType, int)> _inFlightRemovalKeys = <(MediaType, int)>{};

  @override
  Future<void> close() async {
    await _storageSubscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    FavoritesStarted event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final movies = _repository.getFavorites(mediaType: MediaType.movie);
      final tvShows = _repository.getFavorites(mediaType: MediaType.tv);
      final hasItems = movies.isNotEmpty || tvShows.isNotEmpty;

      emit(
        state.copyWith(
          selectedMediaType: event.initialMediaType,
          movies: movies,
          tvShows: tvShows,
          status: hasItems ? FavoritesStatus.success : FavoritesStatus.loading,
          clearError: true,
        ),
      );

      await _hydrate(emit, event.initialMediaType);
      await _checkPendingGuestMerge(emit, event.initialMediaType);
    } catch (_) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          isHydrating: false,
          errorMessage: AppString.failedToLoadFavorites,
        ),
      );
    }
  }

  Future<void> _onMediaTypeChanged(
    FavoritesMediaTypeChanged event,
    Emitter<FavoritesState> emit,
  ) async {
    if (event.mediaType == state.selectedMediaType &&
        state.status == FavoritesStatus.success) {
      return;
    }

    emit(
      state.copyWith(
        selectedMediaType: event.mediaType,
        scrollResetNonce: state.scrollResetNonce + 1,
        clearError: true,
      ),
    );

    await _hydrate(emit, event.mediaType);
  }

  Future<void> _checkPendingGuestMerge(
    Emitter<FavoritesState> emit,
    MediaType activeMediaType,
  ) async {
    if (_repository.getPendingGuestFavoritesToMerge().isEmpty) return;
    final otherType = activeMediaType == MediaType.movie
        ? MediaType.tv
        : MediaType.movie;
    try {
      await _repository.hydrateFavorites(otherType);
    } catch (_) {
      // Proceed with local comparison if syncing the other tab fails.
    }
    final pendingCount = _repository.getPendingGuestFavoritesToMerge().length;
    if (pendingCount > 0 && state.pendingGuestMergeCount != pendingCount) {
      emit(state.copyWith(pendingGuestMergeCount: pendingCount));
    }
  }

  Future<void> _onRefreshed(
    FavoritesRefreshed event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final movies = _repository.getFavorites(mediaType: MediaType.movie);
      final tvShows = _repository.getFavorites(mediaType: MediaType.tv);
      emit(
        state.copyWith(
          movies: movies,
          tvShows: tvShows,
          status: FavoritesStatus.success,
          isHydrating: true,
          clearError: true,
        ),
      );
      await _hydrate(emit, state.selectedMediaType, forceRefresh: true);
      await _checkPendingGuestMerge(emit, state.selectedMediaType);
    } catch (_) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          isHydrating: false,
          errorMessage: AppString.failedToLoadFavorites,
        ),
      );
    }
  }

  Future<void> _onItemRemoved(
    FavoritesItemRemoved event,
    Emitter<FavoritesState> emit,
  ) async {
    final item = event.item;
    final key = (item.mediaType, item.id);
    if (!_inFlightRemovalKeys.add(key)) return;

    final isMovie = item.mediaType == MediaType.movie;
    final currentList = isMovie ? state.movies : state.tvShows;
    final originalIndex = currentList.indexWhere((e) => e.id == item.id);
    if (originalIndex < 0) {
      _inFlightRemovalKeys.remove(key);
      return;
    }

    final nextMovies = isMovie
        ? state.movies.where((m) => m.id != item.id).toList(growable: false)
        : state.movies;
    final nextTvShows = isMovie
        ? state.tvShows
        : state.tvShows.where((s) => s.id != item.id).toList(growable: false);

    emit(state.copyWith(movies: nextMovies, tvShows: nextTvShows));

    try {
      await _repository.removeFavorite(
        mediaType: item.mediaType,
        id: item.id,
      );
      emit(
        state.copyWith(
          lastRemovedItem: item,
          removedNonce: state.removedNonce + 1,
        ),
      );
    } catch (error) {
      final latestList = isMovie ? state.movies : state.tvShows;
      var updatedMovies = state.movies;
      var updatedTvShows = state.tvShows;
      if (!latestList.any((e) => e.id == item.id)) {
        final restored = List.of(latestList)
          ..insert(originalIndex.clamp(0, latestList.length), item);
        if (isMovie) {
          updatedMovies = List.unmodifiable(restored);
        } else {
          updatedTvShows = List.unmodifiable(restored);
        }
      }
      emit(
        state.copyWith(
          movies: updatedMovies,
          tvShows: updatedTvShows,
          clearLastRemovedItem: true,
          errorMessage: _errorMessageFor(error),
          errorNonce: state.errorNonce + 1,
        ),
      );
    } finally {
      _inFlightRemovalKeys.remove(key);
    }
  }

  Future<void> _onItemRestored(
    FavoritesItemRestored event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      await _repository.saveFavorite(event.item);
      _emitCurrentFromRepository(emit);
    } catch (error) {
      emit(
        state.copyWith(
          errorMessage: _errorMessageFor(error),
          errorNonce: state.errorNonce + 1,
        ),
      );
    }
  }

  void _onStorageChanged(
    FavoritesStorageChanged event,
    Emitter<FavoritesState> emit,
  ) {
    _emitCurrentFromRepository(emit);
  }

  Future<void> _onGuestMergeAccepted(
    FavoritesGuestMergeAccepted event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(state.copyWith(pendingGuestMergeCount: 0));
    try {
      await _repository.mergeGuestFavorites();
      _emitCurrentFromRepository(emit);
    } catch (error) {
      emit(
        state.copyWith(
          errorMessage: _errorMessageFor(error),
          errorNonce: state.errorNonce + 1,
        ),
      );
    }
  }

  String _errorMessageFor(Object error) =>
      error is Failure ? error.message : AppString.failedToLoadFavorites;

  Future<void> _onGuestMergeDiscarded(
    FavoritesGuestMergeDiscarded event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(state.copyWith(pendingGuestMergeCount: 0));
    try {
      await _repository.discardGuestFavorites();
    } catch (_) {
      // Keep current signed-in favorites intact.
    }
  }

  void _emitCurrentFromRepository(Emitter<FavoritesState> emit) {
    try {
      final movies = _repository.getFavorites(mediaType: MediaType.movie);
      final tvShows = _repository.getFavorites(mediaType: MediaType.tv);
      emit(
        state.copyWith(
          movies: movies,
          tvShows: tvShows,
          status: state.status == FavoritesStatus.initial
              ? FavoritesStatus.success
              : state.status,
        ),
      );
    } catch (_) {
      // Keep current state intact if reading transient storage state fails.
    }
  }

  Future<void> _hydrate(
    Emitter<FavoritesState> emit,
    MediaType mediaType, {
    bool forceRefresh = false,
  }) async {
    final token = ++_hydrationToken;
    emit(state.copyWith(isHydrating: true));

    try {
      final hydrated = await _repository.hydrateFavorites(
        mediaType,
        forceRefresh: forceRefresh,
      );
      if (token != _hydrationToken) return;

      emit(
        state.copyWith(
          status: FavoritesStatus.success,
          movies: mediaType == MediaType.movie
              ? hydrated
              : _repository.getFavorites(mediaType: MediaType.movie),
          tvShows: mediaType == MediaType.tv
              ? hydrated
              : _repository.getFavorites(mediaType: MediaType.tv),
          isHydrating: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (token != _hydrationToken) return;
      emit(
        state.copyWith(
          status: FavoritesStatus.success,
          isHydrating: false,
        ),
      );
    }
  }
}
