import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';

import 'search_media_type.dart';

class SearchResultItem extends Equatable {
  const SearchResultItem({
    required this.id,
    required this.mediaType,
    required this.title,
    required this.overview,
    this.originalTitle,
    this.posterUrl,
    this.backdropUrl,
    this.genreIds = const [],
    this.genres = const [],
    this.releaseDate,
    this.releaseYear,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.adult = false,
    this.originalLanguage,
    this.runtimeMinutes,
    this.seasonsCount,
  });

  final int id;
  final SearchMediaType mediaType;
  final String title;
  final String? originalTitle;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final List<int> genreIds;
  final List<Genre> genres;
  final String? releaseDate;
  final String? releaseYear;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final bool adult;
  final String? originalLanguage;
  final int? runtimeMinutes;
  final int? seasonsCount;

  SearchResultItem copyWith({
    int? id,
    SearchMediaType? mediaType,
    String? title,
    String? originalTitle,
    String? overview,
    String? posterUrl,
    String? backdropUrl,
    List<int>? genreIds,
    List<Genre>? genres,
    String? releaseDate,
    String? releaseYear,
    double? voteAverage,
    int? voteCount,
    double? popularity,
    bool? adult,
    String? originalLanguage,
    int? runtimeMinutes,
    int? seasonsCount,
  }) {
    return SearchResultItem(
      id: id ?? this.id,
      mediaType: mediaType ?? this.mediaType,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      overview: overview ?? this.overview,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      genreIds: genreIds ?? this.genreIds,
      genres: genres ?? this.genres,
      releaseDate: releaseDate ?? this.releaseDate,
      releaseYear: releaseYear ?? this.releaseYear,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      popularity: popularity ?? this.popularity,
      adult: adult ?? this.adult,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      seasonsCount: seasonsCount ?? this.seasonsCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    mediaType,
    title,
    originalTitle,
    overview,
    posterUrl,
    backdropUrl,
    genreIds,
    genres,
    releaseDate,
    releaseYear,
    voteAverage,
    voteCount,
    popularity,
    adult,
    originalLanguage,
    runtimeMinutes,
    seasonsCount,
  ];
}
