import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';

export 'package:popular_movies/core/data/models/genre_model.dart';

part 'movie_details_model.g.dart';

@JsonSerializable()
class BelongsToCollectionModel extends Equatable {
  const BelongsToCollectionModel({
    this.id = 0,
    this.name = '',
    this.posterPath,
    this.backdropPath,
  });

  factory BelongsToCollectionModel.fromJson(Map<String, dynamic> json) =>
      _$BelongsToCollectionModelFromJson(json);

  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'poster_path')
  final String? posterPath;

  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;

  Map<String, dynamic> toJson() => _$BelongsToCollectionModelToJson(this);

  @override
  List<Object?> get props => [id, name, posterPath, backdropPath];
}

@JsonSerializable()
class ProductionCompanyModel extends Equatable {
  const ProductionCompanyModel({
    this.id = 0,
    this.logoPath,
    this.name = '',
    this.originCountry = '',
  });

  factory ProductionCompanyModel.fromJson(Map<String, dynamic> json) =>
      _$ProductionCompanyModelFromJson(json);

  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'logo_path')
  final String? logoPath;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'origin_country')
  final String originCountry;

  Map<String, dynamic> toJson() => _$ProductionCompanyModelToJson(this);

  @override
  List<Object?> get props => [id, logoPath, name, originCountry];
}

@JsonSerializable()
class ProductionCountryModel extends Equatable {
  const ProductionCountryModel({this.iso31661 = '', this.name = ''});

  factory ProductionCountryModel.fromJson(Map<String, dynamic> json) =>
      _$ProductionCountryModelFromJson(json);

  @JsonKey(name: 'iso_3166_1')
  final String iso31661;

  @JsonKey(name: 'name')
  final String name;

  Map<String, dynamic> toJson() => _$ProductionCountryModelToJson(this);

  @override
  List<Object?> get props => [iso31661, name];
}

@JsonSerializable()
class SpokenLanguageModel extends Equatable {
  const SpokenLanguageModel({
    this.englishName = '',
    this.iso6391 = '',
    this.name = '',
  });

  factory SpokenLanguageModel.fromJson(Map<String, dynamic> json) =>
      _$SpokenLanguageModelFromJson(json);

  @JsonKey(name: 'english_name')
  final String englishName;

  @JsonKey(name: 'iso_639_1')
  final String iso6391;

  @JsonKey(name: 'name')
  final String name;

  Map<String, dynamic> toJson() => _$SpokenLanguageModelToJson(this);

  @override
  List<Object?> get props => [englishName, iso6391, name];
}

@JsonSerializable(explicitToJson: true)
class MovieDetailsModel extends Equatable {
  const MovieDetailsModel({
    this.adult = false,
    this.backdropPath,
    this.belongsToCollection,
    this.budget = 0,
    this.genres = const [],
    this.homepage,
    this.id,
    this.imdbId,
    this.originCountry = const [],
    this.originalLanguage,
    this.originalTitle,
    this.overview,
    this.popularity,
    this.posterPath,
    this.productionCompanies = const [],
    this.productionCountries = const [],
    this.releaseDate,
    this.revenue = 0,
    this.runtime,
    this.softcore = false,
    this.spokenLanguages = const [],
    this.status,
    this.tagline,
    this.title,
    this.video = false,
    this.voteAverage,
    this.voteCount,
  });

  factory MovieDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailsModelFromJson(json);

  @JsonKey(name: 'adult')
  final bool adult;

  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;

  @JsonKey(name: 'belongs_to_collection')
  final BelongsToCollectionModel? belongsToCollection;

  @JsonKey(name: 'budget')
  final int budget;

  @JsonKey(name: 'genres')
  final List<GenreModel> genres;

  @JsonKey(name: 'homepage')
  final String? homepage;

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'imdb_id')
  final String? imdbId;

  @JsonKey(name: 'origin_country')
  final List<String> originCountry;

  @JsonKey(name: 'original_language')
  final String? originalLanguage;

  @JsonKey(name: 'original_title')
  final String? originalTitle;

  @JsonKey(name: 'overview')
  final String? overview;

  @JsonKey(name: 'popularity')
  final double? popularity;

  @JsonKey(name: 'poster_path')
  final String? posterPath;

  @JsonKey(name: 'production_companies')
  final List<ProductionCompanyModel> productionCompanies;

  @JsonKey(name: 'production_countries')
  final List<ProductionCountryModel> productionCountries;

  @JsonKey(name: 'release_date')
  final String? releaseDate;

  @JsonKey(name: 'revenue')
  final int revenue;

  @JsonKey(name: 'runtime')
  final int? runtime;

  @JsonKey(name: 'softcore')
  final bool softcore;

  @JsonKey(name: 'spoken_languages')
  final List<SpokenLanguageModel> spokenLanguages;

  @JsonKey(name: 'status')
  final String? status;

  @JsonKey(name: 'tagline')
  final String? tagline;

  @JsonKey(name: 'title')
  final String? title;

  @JsonKey(name: 'video')
  final bool video;

  @JsonKey(name: 'vote_average')
  final double? voteAverage;

  @JsonKey(name: 'vote_count')
  final int? voteCount;

  Map<String, dynamic> toJson() => _$MovieDetailsModelToJson(this);

  @override
  List<Object?> get props => [
    adult,
    backdropPath,
    belongsToCollection,
    budget,
    genres,
    homepage,
    id,
    imdbId,
    originCountry,
    originalLanguage,
    originalTitle,
    overview,
    popularity,
    posterPath,
    productionCompanies,
    productionCountries,
    releaseDate,
    revenue,
    runtime,
    softcore,
    spokenLanguages,
    status,
    tagline,
    title,
    video,
    voteAverage,
    voteCount,
  ];
}
