import 'package:equatable/equatable.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/entities/search_result_item.dart';

enum SearchStatus { initial, loading, success, failure }

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.selectedMediaType = SearchMediaType.movie,
    this.selectedYear,
    this.status = SearchStatus.initial,
    this.results = const [],
    this.page = 1,
    this.totalResults = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.favoriteMovieIds = const {},
    this.favoriteTvShowIds = const {},
    this.paginationErrorMessage,
    this.paginationErrorNonce = 0,
    this.scrollResetNonce = 0,
    this.inputResetNonce = 0,
  });

  final String query;
  final SearchMediaType selectedMediaType;
  final int? selectedYear;

  final SearchStatus status;
  final List<SearchResultItem> results;
  final int page;
  final int totalResults;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;

  final Set<int> favoriteMovieIds;
  final Set<int> favoriteTvShowIds;

  final String? paginationErrorMessage;
  final int paginationErrorNonce;
  final int scrollResetNonce;
  final int inputResetNonce;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      selectedMediaType != SearchMediaType.movie ||
      selectedYear != null;

  bool isFavorite(SearchResultItem item) => switch (item.mediaType) {
    SearchMediaType.movie => favoriteMovieIds.contains(item.id),
    SearchMediaType.tv => favoriteTvShowIds.contains(item.id),
  };

  SearchState copyWith({
    String? query,
    SearchMediaType? selectedMediaType,
    int? selectedYear,
    bool clearSelectedYear = false,
    SearchStatus? status,
    List<SearchResultItem>? results,
    int? page,
    int? totalResults,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    Set<int>? favoriteMovieIds,
    Set<int>? favoriteTvShowIds,
    String? paginationErrorMessage,
    bool clearPaginationError = false,
    int? paginationErrorNonce,
    int? scrollResetNonce,
    int? inputResetNonce,
  }) {
    return SearchState(
      query: query ?? this.query,
      selectedMediaType: selectedMediaType ?? this.selectedMediaType,
      selectedYear: clearSelectedYear
          ? null
          : (selectedYear ?? this.selectedYear),
      status: status ?? this.status,
      results: results ?? this.results,
      page: page ?? this.page,
      totalResults: totalResults ?? this.totalResults,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      favoriteMovieIds: favoriteMovieIds ?? this.favoriteMovieIds,
      favoriteTvShowIds: favoriteTvShowIds ?? this.favoriteTvShowIds,
      paginationErrorMessage: clearPaginationError
          ? null
          : (paginationErrorMessage ?? this.paginationErrorMessage),
      paginationErrorNonce: paginationErrorNonce ?? this.paginationErrorNonce,
      scrollResetNonce: scrollResetNonce ?? this.scrollResetNonce,
      inputResetNonce: inputResetNonce ?? this.inputResetNonce,
    );
  }

  @override
  List<Object?> get props => [
    query,
    selectedMediaType,
    selectedYear,
    status,
    results,
    page,
    totalResults,
    hasMore,
    isLoadingMore,
    errorMessage,
    favoriteMovieIds,
    favoriteTvShowIds,
    paginationErrorMessage,
    paginationErrorNonce,
    scrollResetNonce,
    inputResetNonce,
  ];
}
