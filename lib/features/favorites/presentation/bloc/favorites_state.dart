import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';

import '../../domain/entities/favorite_media.dart';

enum FavoritesStatus { initial, loading, success, failure }

class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.selectedMediaType = MediaType.movie,
    this.movies = const [],
    this.tvShows = const [],
    this.isHydrating = false,
    this.lastRemovedItem,
    this.removedNonce = 0,
    this.errorMessage,
    this.errorNonce = 0,
    this.scrollResetNonce = 0,
    this.pendingGuestMergeCount = 0,
  });

  final FavoritesStatus status;
  final MediaType selectedMediaType;
  final List<FavoriteMedia> movies;
  final List<FavoriteMedia> tvShows;
  final bool isHydrating;
  final FavoriteMedia? lastRemovedItem;
  final int removedNonce;
  final String? errorMessage;
  final int errorNonce;
  final int scrollResetNonce;
  final int pendingGuestMergeCount;

  List<FavoriteMedia> get visibleItems =>
      selectedMediaType == MediaType.movie ? movies : tvShows;

  FavoritesState copyWith({
    FavoritesStatus? status,
    MediaType? selectedMediaType,
    List<FavoriteMedia>? movies,
    List<FavoriteMedia>? tvShows,
    bool? isHydrating,
    FavoriteMedia? lastRemovedItem,
    bool clearLastRemovedItem = false,
    int? removedNonce,
    String? errorMessage,
    bool clearError = false,
    int? errorNonce,
    int? scrollResetNonce,
    int? pendingGuestMergeCount,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      selectedMediaType: selectedMediaType ?? this.selectedMediaType,
      movies: movies ?? this.movies,
      tvShows: tvShows ?? this.tvShows,
      isHydrating: isHydrating ?? this.isHydrating,
      lastRemovedItem: clearLastRemovedItem
          ? null
          : (lastRemovedItem ?? this.lastRemovedItem),
      removedNonce: removedNonce ?? this.removedNonce,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorNonce: errorNonce ?? this.errorNonce,
      scrollResetNonce: scrollResetNonce ?? this.scrollResetNonce,
      pendingGuestMergeCount:
          pendingGuestMergeCount ?? this.pendingGuestMergeCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedMediaType,
    movies,
    tvShows,
    isHydrating,
    lastRemovedItem,
    removedNonce,
    errorMessage,
    errorNonce,
    scrollResetNonce,
    pendingGuestMergeCount,
  ];
}
