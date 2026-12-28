import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';

class FavoriteMedia extends Equatable {
  const FavoriteMedia({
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
    this.runtimeMinutes,
    this.seasonsCount,
    required this.savedAt,
    this.languageCode = '',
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
  final int? runtimeMinutes;
  final int? seasonsCount;
  final DateTime savedAt;
  final String languageCode;

  String? get releaseYear => extractIsoYear(releaseDate);

  bool get isStub => title.trim().isEmpty;

  bool get needsMetadataEnrichment =>
      isStub ||
      (mediaType == MediaType.movie && runtimeMinutes == null) ||
      (mediaType == MediaType.tv &&
          ((runtimeMinutes == null && seasonsCount == null) || genres.isEmpty));

  bool needsRefreshForLanguage(String currentLanguage) =>
      languageCode.isNotEmpty && languageCode != currentLanguage;

  FavoriteMedia copyWith({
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
    int? runtimeMinutes,
    int? seasonsCount,
    DateTime? savedAt,
    String? languageCode,
  }) {
    return FavoriteMedia(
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
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      seasonsCount: seasonsCount ?? this.seasonsCount,
      savedAt: savedAt ?? this.savedAt,
      languageCode: languageCode ?? this.languageCode,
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
    runtimeMinutes,
    seasonsCount,
    savedAt,
    languageCode,
  ];
}
