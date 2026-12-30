import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';

import '../../domain/entities/tv_show_category.dart';

enum TvShowsStatus { initial, loading, success, failure }

class TvShowsState extends Equatable {
  const TvShowsState({
    this.selectedCategory = TvShowCategory.popular,
    this.status = TvShowsStatus.initial,
    this.shows = const [],
    this.page = 1,
    this.totalResults = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.paginationErrorMessage,
    this.paginationErrorNonce = 0,
    this.scrollResetNonce = 0,
    this.favoriteTvShowIds = const {},
  });

  final TvShowCategory selectedCategory;
  final TvShowsStatus status;
  final List<TvShow> shows;
  final int page;
  final int totalResults;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;
  final String? paginationErrorMessage;
  final int paginationErrorNonce;
  final int scrollResetNonce;
  final Set<int> favoriteTvShowIds;

  bool isFavorite(int tvShowId) => favoriteTvShowIds.contains(tvShowId);

  TvShowsState copyWith({
    TvShowCategory? selectedCategory,
    TvShowsStatus? status,
    List<TvShow>? shows,
    int? page,
    int? totalResults,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    String? paginationErrorMessage,
    bool clearPaginationError = false,
    int? paginationErrorNonce,
    int? scrollResetNonce,
    Set<int>? favoriteTvShowIds,
  }) => TvShowsState(
    selectedCategory: selectedCategory ?? this.selectedCategory,
    status: status ?? this.status,
    shows: shows ?? this.shows,
    page: page ?? this.page,
    totalResults: totalResults ?? this.totalResults,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    paginationErrorMessage: clearPaginationError
        ? null
        : (paginationErrorMessage ?? this.paginationErrorMessage),
    paginationErrorNonce: paginationErrorNonce ?? this.paginationErrorNonce,
    scrollResetNonce: scrollResetNonce ?? this.scrollResetNonce,
    favoriteTvShowIds: favoriteTvShowIds ?? this.favoriteTvShowIds,
  );

  @override
  List<Object?> get props => [
    selectedCategory,
    status,
    shows,
    page,
    totalResults,
    hasMore,
    isLoadingMore,
    errorMessage,
    paginationErrorMessage,
    paginationErrorNonce,
    scrollResetNonce,
    favoriteTvShowIds,
  ];
}
