import 'package:equatable/equatable.dart';

import '../../domain/entities/tv_show_category.dart';

sealed class TvShowsEvent extends Equatable {
  const TvShowsEvent();

  @override
  List<Object?> get props => [];
}

final class TvShowsStarted extends TvShowsEvent {
  const TvShowsStarted({this.initialCategory = TvShowCategory.popular});

  final TvShowCategory initialCategory;

  @override
  List<Object?> get props => [initialCategory];
}

final class TvShowsCategoryChanged extends TvShowsEvent {
  const TvShowsCategoryChanged(this.category);

  final TvShowCategory category;

  @override
  List<Object?> get props => [category];
}

final class TvShowsNextPageRequested extends TvShowsEvent {
  const TvShowsNextPageRequested();
}

final class TvShowsRefreshed extends TvShowsEvent {
  const TvShowsRefreshed();
}

final class TvShowsFavoriteToggled extends TvShowsEvent {
  const TvShowsFavoriteToggled(this.tvShowId);

  final int tvShowId;

  @override
  List<Object?> get props => [tvShowId];
}

final class TvShowsFavoritesSynced extends TvShowsEvent {
  const TvShowsFavoritesSynced();
}
