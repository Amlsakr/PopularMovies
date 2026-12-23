import 'package:popular_movies/core/presentation/details/media_details_state.dart';

import '../../domain/entities/tv_show_details.dart';

typedef TvShowDetailsLoadStatus = MediaDetailsLoadStatus;

class TvShowDetailsState
    extends MediaDetailsState<TvShowDetails, TvShowDetailsState> {
  const TvShowDetailsState({
    int tvId = 0,
    super.status,
    super.details,
    super.isFavorite,
    this.isInWatchlist = false,
    super.isRefreshing,
    super.errorMessage,
    super.refreshErrorMessage,
    super.refreshErrorNonce,
  }) : super(mediaId: tvId);

  int get tvId => mediaId;
  final bool isInWatchlist;

  TvShowDetailsState copyWith({
    int? tvId,
    TvShowDetailsLoadStatus? status,
    TvShowDetails? details,
    bool? isFavorite,
    bool? isInWatchlist,
    bool? isRefreshing,
    String? errorMessage,
    String? refreshErrorMessage,
    int? refreshErrorNonce,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearDetails = false,
  }) {
    return TvShowDetailsState(
      tvId: tvId ?? this.tvId,
      status: status ?? this.status,
      details: clearDetails ? null : (details ?? this.details),
      isFavorite: isFavorite ?? this.isFavorite,
      isInWatchlist: isInWatchlist ?? this.isInWatchlist,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      refreshErrorMessage: clearRefreshError
          ? null
          : (refreshErrorMessage ?? this.refreshErrorMessage),
      refreshErrorNonce: refreshErrorNonce ?? this.refreshErrorNonce,
    );
  }

  @override
  TvShowDetailsState copyWithCore({
    int? mediaId,
    MediaDetailsLoadStatus? status,
    TvShowDetails? details,
    bool? isFavorite,
    bool? isRefreshing,
    String? errorMessage,
    String? refreshErrorMessage,
    int? refreshErrorNonce,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearDetails = false,
  }) {
    return copyWith(
      tvId: mediaId,
      status: status,
      details: details,
      isFavorite: isFavorite,
      isRefreshing: isRefreshing,
      errorMessage: errorMessage,
      refreshErrorMessage: refreshErrorMessage,
      refreshErrorNonce: refreshErrorNonce,
      clearError: clearError,
      clearRefreshError: clearRefreshError,
      clearDetails: clearDetails,
    );
  }

  @override
  List<Object?> get props => [...coreProps, isInWatchlist];
}
