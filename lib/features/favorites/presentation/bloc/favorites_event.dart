import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';

import '../../domain/entities/favorite_media.dart';

sealed class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => [];
}

final class FavoritesStarted extends FavoritesEvent {
  const FavoritesStarted({this.initialMediaType = MediaType.movie});

  final MediaType initialMediaType;

  @override
  List<Object?> get props => [initialMediaType];
}

final class FavoritesMediaTypeChanged extends FavoritesEvent {
  const FavoritesMediaTypeChanged(this.mediaType);

  final MediaType mediaType;

  @override
  List<Object?> get props => [mediaType];
}

final class FavoritesRefreshed extends FavoritesEvent {
  const FavoritesRefreshed();
}

final class FavoritesItemRemoved extends FavoritesEvent {
  const FavoritesItemRemoved(this.item);

  final FavoriteMedia item;

  @override
  List<Object?> get props => [item];
}

final class FavoritesItemRestored extends FavoritesEvent {
  const FavoritesItemRestored(this.item);

  final FavoriteMedia item;

  @override
  List<Object?> get props => [item];
}

final class FavoritesStorageChanged extends FavoritesEvent {
  const FavoritesStorageChanged();
}

final class FavoritesGuestMergeAccepted extends FavoritesEvent {
  const FavoritesGuestMergeAccepted();
}

final class FavoritesGuestMergeDiscarded extends FavoritesEvent {
  const FavoritesGuestMergeDiscarded();
}
