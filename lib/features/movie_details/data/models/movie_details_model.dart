import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/data/models/media_metadata_model.dart';

export 'package:popular_movies/core/data/models/genre_model.dart';
export 'package:popular_movies/core/data/models/media_metadata_model.dart';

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

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'poster_path')
  final String? posterPath;

  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;

  Map<String, dynamic> toJson() => _$BelongsToCollectionModelToJson(this);

  @override
  List<Object?> get props => [id, name, posterPath, backdropPath];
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

  @JsonKey(name: 'adult', defaultValue: false)
  final bool adult;

  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;

  @JsonKey(name: 'belongs_to_collection')
  final BelongsToCollectionModel? belongsToCollection;

  @JsonKey(name: 'budget', defaultValue: 0)
  final int budget;

  @JsonKey(name: 'genres', defaultValue: <GenreModel>[])
  final List<GenreModel> genres;

  @JsonKey(name: 'homepage')
  final String? homepage;

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'imdb_id')
  final String? imdbId;

  @JsonKey(name: 'origin_country', defaultValue: <String>[])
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

  @JsonKey(
    name: 'production_companies',
    defaultValue: <ProductionCompanyModel>[],
  )
  final List<ProductionCompanyModel> productionCompanies;

  @JsonKey(
    name: 'production_countries',
    defaultValue: <ProductionCountryModel>[],
  )
  final List<ProductionCountryModel> productionCountries;

  @JsonKey(name: 'release_date')
  final String? releaseDate;

  @JsonKey(name: 'revenue', defaultValue: 0)
  final int revenue;

  @JsonKey(name: 'runtime')
  final int? runtime;

  @JsonKey(name: 'softcore', defaultValue: false)
  final bool softcore;

  @JsonKey(name: 'spoken_languages', defaultValue: <SpokenLanguageModel>[])
  final List<SpokenLanguageModel> spokenLanguages;

  @JsonKey(name: 'status')
  final String? status;

  @JsonKey(name: 'tagline')
  final String? tagline;

  @JsonKey(name: 'title')
  final String? title;

  @JsonKey(name: 'video', defaultValue: false)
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
