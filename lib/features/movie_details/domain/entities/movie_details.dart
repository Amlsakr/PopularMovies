import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';

export 'package:popular_movies/core/domain/entities/genre.dart';
export 'package:popular_movies/core/domain/entities/media_metadata.dart';

class MovieCollection extends Equatable {
  const MovieCollection({
    required this.id,
    required this.name,
    this.posterUrl,
    this.backdropUrl,
  });

  final int id;
  final String name;
  final String? posterUrl;
  final String? backdropUrl;

  @override
  List<Object?> get props => [id, name, posterUrl, backdropUrl];
}

class MovieDetails extends Equatable {
  const MovieDetails({
    required this.id,
    required this.title,
    this.originalTitle = '',
    this.overview = '',
    this.tagline = '',
    this.status = '',
    this.releaseDate,
    this.runtime,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.budget = 0,
    this.revenue = 0,
    this.posterUrl,
    this.backdropUrl,
    this.homepage,
    this.imdbId,
    this.originalLanguage = '',
    this.originCountry = const [],
    this.genres = const [],
    this.belongsToCollection,
    this.productionCompanies = const [],
    this.productionCountries = const [],
    this.spokenLanguages = const [],
    this.adult = false,
    this.video = false,
  });

  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String tagline;
  final String status;
  final String? releaseDate;
  final int? runtime;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final int budget;
  final int revenue;
  final String? posterUrl;
  final String? backdropUrl;
  final String? homepage;
  final String? imdbId;
  final String originalLanguage;
  final List<String> originCountry;
  final List<Genre> genres;
  final MovieCollection? belongsToCollection;
  final List<ProductionCompany> productionCompanies;
  final List<ProductionCountry> productionCountries;
  final List<SpokenLanguage> spokenLanguages;
  final bool adult;
  final bool video;

  String? get releaseYear => extractIsoYear(releaseDate);

  @override
  List<Object?> get props => [
    id,
    title,
    originalTitle,
    overview,
    tagline,
    status,
    releaseDate,
    runtime,
    voteAverage,
    voteCount,
    popularity,
    budget,
    revenue,
    posterUrl,
    backdropUrl,
    homepage,
    imdbId,
    originalLanguage,
    originCountry,
    genres,
    belongsToCollection,
    productionCompanies,
    productionCountries,
    spokenLanguages,
    adult,
    video,
  ];
}
