import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/presentation/details/media_details_loader_mixin.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../domain/entities/tv_show_details.dart';
import '../../domain/repositories/tv_show_details_repository.dart';
import 'tv_show_details_event.dart';
import 'tv_show_details_state.dart';

@injectable
class TvShowDetailsBloc extends Bloc<TvShowDetailsEvent, TvShowDetailsState>
    with
        MediaDetailsLoaderMixin<
          TvShowDetailsEvent,
          TvShowDetails,
          TvShowDetailsState
        > {
  TvShowDetailsBloc(this._repository) : super(const TvShowDetailsState()) {
    on<TvShowDetailsStarted>((event, emit) => handleStarted(event.tvId, emit));
    on<TvShowDetailsRefreshed>((_, emit) => handleRefreshed(emit));
    on<TvShowDetailsFavoriteToggled>(
      (_, emit) => handleFavoriteToggled(emit),
      transformer: MediaDetailsLoaderMixin.sequential(),
    );
    on<TvShowDetailsWatchlistToggled>(
      _onWatchlistToggled,
      transformer: MediaDetailsLoaderMixin.sequential(),
    );
  }

  final TvShowDetailsRepository _repository;

  @override
  Future<Result<TvShowDetails>> fetchDetails(
    int id, {
    required bool forceRefresh,
  }) => _repository.getTvShowDetails(id, forceRefresh: forceRefresh);

  @override
  Set<int> readFavoriteIds() => _repository.getFavoriteTvShowIds();

  @override
  Future<void> saveFavoriteIds(Set<int> ids) =>
      _repository.saveFavoriteTvShowIds(ids);

  @override
  String get invalidIdErrorMessage => AppString.failedToLoadTvShowDetails;

  @override
  TvShowDetailsState onBeforeLoad(TvShowDetailsState state, int id) =>
      state.copyWith(
        isInWatchlist: _repository.getWatchlistTvShowIds().contains(id),
      );

  @override
  TvShowDetailsState onInvalidId(TvShowDetailsState state) =>
      state.copyWith(isInWatchlist: false);

  Future<void> _onWatchlistToggled(
    TvShowDetailsWatchlistToggled event,
    Emitter<TvShowDetailsState> emit,
  ) async {
    final currentTvId = state.tvId;
    if (currentTvId <= 0) return;

    final previousWatchlist = state.isInWatchlist;
    final nextWatchlist = !previousWatchlist;
    emit(state.copyWith(isInWatchlist: nextWatchlist));

    try {
      final updated = MediaDetailsLoaderMixin.toggleIdInSet(
        _repository.getWatchlistTvShowIds(),
        currentTvId,
        add: nextWatchlist,
      );
      await _repository.saveWatchlistTvShowIds(updated);
    } catch (_) {
      if (state.mediaId == currentTvId) {
        emit(state.copyWith(isInWatchlist: previousWatchlist));
      }
    }
  }
}
