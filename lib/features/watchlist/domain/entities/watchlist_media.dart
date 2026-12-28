import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';

/// Composite key `(mediaType, mediaId)` so a movie and TV show sharing the
/// same numeric TMDB ID never collide.
typedef WatchlistKey = (MediaType mediaType, int mediaId);

class WatchlistMedia extends Equatable {
  const WatchlistMedia({
    required this.id,
    required this.mediaType,
    required this.title,
    this.overview = '',
    this.posterUrl,
    this.backdropUrl,
    this.releaseDate,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.genreIds = const [],
    this.genres = const [],
    this.originalLanguage,
  });

  final int id;
  final MediaType mediaType;
  final String title;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final String? releaseDate;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;
  final List<Genre> genres;
  final String? originalLanguage;

  WatchlistKey get key => (mediaType, id);

  String? get releaseYear => extractIsoYear(releaseDate);

  WatchlistMedia copyWith({
    int? id,
    MediaType? mediaType,
    String? title,
    String? overview,
    String? posterUrl,
    String? backdropUrl,
    String? releaseDate,
    double? voteAverage,
    int? voteCount,
    List<int>? genreIds,
    List<Genre>? genres,
    String? originalLanguage,
  }) {
    return WatchlistMedia(
      id: id ?? this.id,
      mediaType: mediaType ?? this.mediaType,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      releaseDate: releaseDate ?? this.releaseDate,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      genreIds: genreIds ?? this.genreIds,
      genres: genres ?? this.genres,
      originalLanguage: originalLanguage ?? this.originalLanguage,
    );
  }

  @override
  List<Object?> get props => [
    id,
    mediaType,
    title,
    overview,
    posterUrl,
    backdropUrl,
    releaseDate,
    voteAverage,
    voteCount,
    genreIds,
    genres,
    originalLanguage,
  ];
}
