import 'package:equatable/equatable.dart';

class TvShow extends Equatable {
  const TvShow({
    required this.id,
    required this.name,
    required this.overview,
    required this.genreIds,
    this.originalName,
    this.posterUrl,
    this.backdropUrl,
    this.firstAirDate,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.adult = false,
    this.originalLanguage,
    this.originCountry = const [],
    this.mediaType,
  });

  final int id;
  final String name;
  final String? originalName;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final List<int> genreIds;
  final String? firstAirDate;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final bool adult;
  final String? originalLanguage;
  final List<String> originCountry;
  final String? mediaType;

  @override
  List<Object?> get props => [
    id,
    name,
    originalName,
    overview,
    posterUrl,
    backdropUrl,
    genreIds,
    firstAirDate,
    voteAverage,
    voteCount,
    popularity,
    adult,
    originalLanguage,
    originCountry,
    mediaType,
  ];
}
