import 'package:equatable/equatable.dart';

enum MediaDetailsLoadStatus { initial, loading, success, failure }

/// Shared base state for media details features (movies, TV shows, etc.).
///
/// The self-referential [Self] type parameter allows [copyWithCore] and shared
/// bloc/view infrastructure to preserve the concrete subclass type.
abstract class MediaDetailsState<T, Self extends MediaDetailsState<T, Self>>
    extends Equatable {
  const MediaDetailsState({
    this.mediaId = 0,
    this.status = MediaDetailsLoadStatus.initial,
    this.details,
    this.isFavorite = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.refreshErrorMessage,
    this.refreshErrorNonce = 0,
  });

  final int mediaId;
  final MediaDetailsLoadStatus status;
  final T? details;
  final bool isFavorite;
  final bool isRefreshing;
  final String? errorMessage;
  final String? refreshErrorMessage;
  final int refreshErrorNonce;

  /// True while no details have been loaded yet and a load is pending/active.
  bool get isInitialLoading =>
      details == null &&
      (status == MediaDetailsLoadStatus.initial ||
          status == MediaDetailsLoadStatus.loading);

  /// True when [mediaId] is valid and a failed load can be retried.
  bool get canRetry => mediaId > 0;

  Self copyWithCore({
    int? mediaId,
    MediaDetailsLoadStatus? status,
    T? details,
    bool? isFavorite,
    bool? isRefreshing,
    String? errorMessage,
    String? refreshErrorMessage,
    int? refreshErrorNonce,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearDetails = false,
  });

  List<Object?> get coreProps => [
    mediaId,
    status,
    details,
    isFavorite,
    isRefreshing,
    errorMessage,
    refreshErrorMessage,
    refreshErrorNonce,
  ];

  @override
  List<Object?> get props => coreProps;
}
