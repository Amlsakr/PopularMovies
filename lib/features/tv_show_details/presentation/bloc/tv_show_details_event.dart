import 'package:equatable/equatable.dart';

sealed class TvShowDetailsEvent extends Equatable {
  const TvShowDetailsEvent();

  @override
  List<Object?> get props => [];
}

final class TvShowDetailsStarted extends TvShowDetailsEvent {
  const TvShowDetailsStarted(this.tvId);

  final int tvId;

  @override
  List<Object?> get props => [tvId];
}

final class TvShowDetailsRefreshed extends TvShowDetailsEvent {
  const TvShowDetailsRefreshed();
}

final class TvShowDetailsFavoriteToggled extends TvShowDetailsEvent {
  const TvShowDetailsFavoriteToggled();
}

final class TvShowDetailsWatchlistToggled extends TvShowDetailsEvent {
  const TvShowDetailsWatchlistToggled();
}
