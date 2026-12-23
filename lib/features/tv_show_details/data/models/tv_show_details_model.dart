import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/data/models/media_metadata_model.dart';

export 'package:popular_movies/core/data/models/genre_model.dart';
export 'package:popular_movies/core/data/models/media_metadata_model.dart';

part 'tv_show_details_model.g.dart';

@JsonSerializable()
class TvCreatorModel extends Equatable {
  const TvCreatorModel({
    this.id = 0,
    this.creditId = '',
    this.name = '',
    this.originalName = '',
    this.gender = 0,
    this.profilePath,
  });

  factory TvCreatorModel.fromJson(Map<String, dynamic> json) =>
      _$TvCreatorModelFromJson(json);

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'credit_id', defaultValue: '')
  final String creditId;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'original_name', defaultValue: '')
  final String originalName;

  @JsonKey(name: 'gender', defaultValue: 0)
  final int gender;

  @JsonKey(name: 'profile_path')
  final String? profilePath;

  Map<String, dynamic> toJson() => _$TvCreatorModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    creditId,
    name,
    originalName,
    gender,
    profilePath,
  ];
}

@JsonSerializable()
class TvNetworkModel extends Equatable {
  const TvNetworkModel({
    this.id = 0,
    this.logoPath,
    this.name = '',
    this.originCountry = '',
  });

  factory TvNetworkModel.fromJson(Map<String, dynamic> json) =>
      _$TvNetworkModelFromJson(json);

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'logo_path')
  final String? logoPath;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'origin_country', defaultValue: '')
  final String originCountry;

  Map<String, dynamic> toJson() => _$TvNetworkModelToJson(this);

  @override
  List<Object?> get props => [id, logoPath, name, originCountry];
}

@JsonSerializable()
class TvSeasonModel extends Equatable {
  const TvSeasonModel({
    this.airDate,
    this.episodeCount = 0,
    this.id = 0,
    this.name = '',
    this.overview = '',
    this.posterPath,
    this.seasonNumber = 0,
    this.voteAverage = 0.0,
  });

  factory TvSeasonModel.fromJson(Map<String, dynamic> json) =>
      _$TvSeasonModelFromJson(json);

  @JsonKey(name: 'air_date')
  final String? airDate;

  @JsonKey(name: 'episode_count', defaultValue: 0)
  final int episodeCount;

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'overview', defaultValue: '')
  final String overview;

  @JsonKey(name: 'poster_path')
  final String? posterPath;

  @JsonKey(name: 'season_number', defaultValue: 0)
  final int seasonNumber;

  @JsonKey(name: 'vote_average', defaultValue: 0.0)
  final double voteAverage;

  Map<String, dynamic> toJson() => _$TvSeasonModelToJson(this);

  @override
  List<Object?> get props => [
    airDate,
    episodeCount,
    id,
    name,
    overview,
    posterPath,
    seasonNumber,
    voteAverage,
  ];
}

@JsonSerializable()
class TvEpisodeSummaryModel extends Equatable {
  const TvEpisodeSummaryModel({
    this.id = 0,
    this.name = '',
    this.overview = '',
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.airDate,
    this.episodeNumber = 0,
    this.episodeType = '',
    this.productionCode = '',
    this.runtime,
    this.seasonNumber = 0,
    this.showId = 0,
    this.stillPath,
  });

  factory TvEpisodeSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$TvEpisodeSummaryModelFromJson(json);

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'overview', defaultValue: '')
  final String overview;

  @JsonKey(name: 'vote_average', defaultValue: 0.0)
  final double voteAverage;

  @JsonKey(name: 'vote_count', defaultValue: 0)
  final int voteCount;

  @JsonKey(name: 'air_date')
  final String? airDate;

  @JsonKey(name: 'episode_number', defaultValue: 0)
  final int episodeNumber;

  @JsonKey(name: 'episode_type', defaultValue: '')
  final String episodeType;

  @JsonKey(name: 'production_code', defaultValue: '')
  final String productionCode;

  @JsonKey(name: 'runtime')
  final int? runtime;

  @JsonKey(name: 'season_number', defaultValue: 0)
  final int seasonNumber;

  @JsonKey(name: 'show_id', defaultValue: 0)
  final int showId;

  @JsonKey(name: 'still_path')
  final String? stillPath;

  Map<String, dynamic> toJson() => _$TvEpisodeSummaryModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    voteAverage,
    voteCount,
    airDate,
    episodeNumber,
    episodeType,
    productionCode,
    runtime,
    seasonNumber,
    showId,
    stillPath,
  ];
}

@JsonSerializable(explicitToJson: true)
class TvShowDetailsModel extends Equatable {
  const TvShowDetailsModel({
    this.adult = false,
    this.backdropPath,
    this.createdBy = const [],
    this.episodeRunTime = const [],
    this.firstAirDate,
    this.genres = const [],
    this.homepage,
    this.id,
    this.inProduction = false,
    this.languages = const [],
    this.lastAirDate,
    this.lastEpisodeToAir,
    this.name,
    this.nextEpisodeToAir,
    this.networks = const [],
    this.numberOfEpisodes = 0,
    this.numberOfSeasons = 0,
    this.originCountry = const [],
    this.originalLanguage,
    this.originalName,
    this.overview,
    this.popularity,
    this.posterPath,
    this.productionCompanies = const [],
    this.productionCountries = const [],
    this.seasons = const [],
    this.softcore = false,
    this.spokenLanguages = const [],
    this.status,
    this.tagline,
    this.type,
    this.voteAverage,
    this.voteCount,
  });

  factory TvShowDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$TvShowDetailsModelFromJson(json);

  @JsonKey(name: 'adult', defaultValue: false)
  final bool adult;

  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;

  @JsonKey(name: 'created_by', defaultValue: <TvCreatorModel>[])
  final List<TvCreatorModel> createdBy;

  @JsonKey(name: 'episode_run_time', defaultValue: <int>[])
  final List<int> episodeRunTime;

  @JsonKey(name: 'first_air_date')
  final String? firstAirDate;

  @JsonKey(name: 'genres', defaultValue: <GenreModel>[])
  final List<GenreModel> genres;

  @JsonKey(name: 'homepage')
  final String? homepage;

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'in_production', defaultValue: false)
  final bool inProduction;

  @JsonKey(name: 'languages', defaultValue: <String>[])
  final List<String> languages;

  @JsonKey(name: 'last_air_date')
  final String? lastAirDate;

  @JsonKey(name: 'last_episode_to_air')
  final TvEpisodeSummaryModel? lastEpisodeToAir;

  @JsonKey(name: 'name')
  final String? name;

  @JsonKey(name: 'next_episode_to_air')
  final TvEpisodeSummaryModel? nextEpisodeToAir;

  @JsonKey(name: 'networks', defaultValue: <TvNetworkModel>[])
  final List<TvNetworkModel> networks;

  @JsonKey(name: 'number_of_episodes', defaultValue: 0)
  final int numberOfEpisodes;

  @JsonKey(name: 'number_of_seasons', defaultValue: 0)
  final int numberOfSeasons;

  @JsonKey(name: 'origin_country', defaultValue: <String>[])
  final List<String> originCountry;

  @JsonKey(name: 'original_language')
  final String? originalLanguage;

  @JsonKey(name: 'original_name')
  final String? originalName;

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

  @JsonKey(name: 'seasons', defaultValue: <TvSeasonModel>[])
  final List<TvSeasonModel> seasons;

  @JsonKey(name: 'softcore', defaultValue: false)
  final bool softcore;

  @JsonKey(name: 'spoken_languages', defaultValue: <SpokenLanguageModel>[])
  final List<SpokenLanguageModel> spokenLanguages;

  @JsonKey(name: 'status')
  final String? status;

  @JsonKey(name: 'tagline')
  final String? tagline;

  @JsonKey(name: 'type')
  final String? type;

  @JsonKey(name: 'vote_average')
  final double? voteAverage;

  @JsonKey(name: 'vote_count')
  final int? voteCount;

  Map<String, dynamic> toJson() => _$TvShowDetailsModelToJson(this);

  @override
  List<Object?> get props => [
    adult,
    backdropPath,
    createdBy,
    episodeRunTime,
    firstAirDate,
    genres,
    homepage,
    id,
    inProduction,
    languages,
    lastAirDate,
    lastEpisodeToAir,
    name,
    nextEpisodeToAir,
    networks,
    numberOfEpisodes,
    numberOfSeasons,
    originCountry,
    originalLanguage,
    originalName,
    overview,
    popularity,
    posterPath,
    productionCompanies,
    productionCountries,
    seasons,
    softcore,
    spokenLanguages,
    status,
    tagline,
    type,
    voteAverage,
    voteCount,
  ];
}
