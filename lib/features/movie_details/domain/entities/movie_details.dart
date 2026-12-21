import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';

export 'package:popular_movies/core/domain/entities/genre.dart';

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

class ProductionCompany extends Equatable {
  const ProductionCompany({
    required this.id,
    required this.name,
    this.logoUrl,
    this.originCountry = '',
  });

  final int id;
  final String name;
  final String? logoUrl;
  final String originCountry;

  @override
  List<Object?> get props => [id, name, logoUrl, originCountry];
}

class ProductionCountry extends Equatable {
  const ProductionCountry({required this.iso31661, required this.name});

  final String iso31661;
  final String name;

  @override
  List<Object?> get props => [iso31661, name];
}

class SpokenLanguage extends Equatable {
  const SpokenLanguage({
    required this.englishName,
    required this.iso6391,
    required this.name,
  });

  final String englishName;
  final String iso6391;
  final String name;

  @override
  List<Object?> get props => [englishName, iso6391, name];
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

  static final RegExp _fourDigitYearPattern = RegExp(r'^\d{4}');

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

  String? get releaseYear {
    final date = releaseDate?.trim();
    if (date == null || !_fourDigitYearPattern.hasMatch(date)) return null;
    return date.substring(0, 4);
  }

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
