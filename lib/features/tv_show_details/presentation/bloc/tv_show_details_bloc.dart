import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/presentation/details/media_details_loader_mixin.dart';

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
  Future<void> persistFavoriteToggle(
    int id, {
    required bool isFavorite,
    TvShowDetails? details,
  }) async {
    if (isFavorite) {
      if (details != null) {
        await _repository.saveFavoriteTvShow(details);
      } else {
        await super.persistFavoriteToggle(id, isFavorite: true);
      }
    } else {
      await _repository.removeFavoriteTvShow(id);
    }
  }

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
  ) => handleOptimisticIdToggle(
    emit: emit,
    isCurrentlyEnabled: state.isInWatchlist,
    buildState: (nextWatchlist) =>
        state.copyWith(isInWatchlist: nextWatchlist),
    readIds: _repository.getWatchlistTvShowIds,
    saveIds: _repository.saveWatchlistTvShowIds,
  );
}
