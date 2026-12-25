import 'package:equatable/equatable.dart';

import '../../../../core/domain/entities/genre.dart';

class Movie extends Equatable {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.genreIds,
    this.genres = const [],
    this.originalTitle,
    this.posterUrl,
    this.backdropUrl,
    this.releaseDate,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.adult = false,
    this.video = false,
    this.originalLanguage,
  });

  final int id;
  final String title;
  final String? originalTitle;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final List<int> genreIds;
  final List<Genre> genres;
  final String? releaseDate;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final bool adult;
  final bool video;
  final String? originalLanguage;

  String? get primaryGenreName => genres.isNotEmpty ? genres.first.name : null;

  bool hasGenre(int genreId) => genreIds.contains(genreId);

  @override
  List<Object?> get props => [
    id,
    title,
    originalTitle,
    overview,
    posterUrl,
    backdropUrl,
    genreIds,
    genres,
    releaseDate,
    voteAverage,
    voteCount,
    popularity,
    adult,
    video,
    originalLanguage,
  ];
}
