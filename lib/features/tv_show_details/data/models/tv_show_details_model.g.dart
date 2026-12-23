// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_show_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TvCreatorModel _$TvCreatorModelFromJson(Map<String, dynamic> json) =>
    TvCreatorModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      creditId: json['credit_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      originalName: json['original_name'] as String? ?? '',
      gender: (json['gender'] as num?)?.toInt() ?? 0,
      profilePath: json['profile_path'] as String?,
    );

Map<String, dynamic> _$TvCreatorModelToJson(TvCreatorModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'credit_id': instance.creditId,
      'name': instance.name,
      'original_name': instance.originalName,
      'gender': instance.gender,
      'profile_path': instance.profilePath,
    };

TvNetworkModel _$TvNetworkModelFromJson(Map<String, dynamic> json) =>
    TvNetworkModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      logoPath: json['logo_path'] as String?,
      name: json['name'] as String? ?? '',
      originCountry: json['origin_country'] as String? ?? '',
    );

Map<String, dynamic> _$TvNetworkModelToJson(TvNetworkModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'logo_path': instance.logoPath,
      'name': instance.name,
      'origin_country': instance.originCountry,
    };

TvSeasonModel _$TvSeasonModelFromJson(Map<String, dynamic> json) =>
    TvSeasonModel(
      airDate: json['air_date'] as String?,
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$TvSeasonModelToJson(TvSeasonModel instance) =>
    <String, dynamic>{
      'air_date': instance.airDate,
      'episode_count': instance.episodeCount,
      'id': instance.id,
      'name': instance.name,
      'overview': instance.overview,
      'poster_path': instance.posterPath,
      'season_number': instance.seasonNumber,
      'vote_average': instance.voteAverage,
    };

TvEpisodeSummaryModel _$TvEpisodeSummaryModelFromJson(
  Map<String, dynamic> json,
) => TvEpisodeSummaryModel(
  id: (json['id'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  overview: json['overview'] as String? ?? '',
  voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
  voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
  airDate: json['air_date'] as String?,
  episodeNumber: (json['episode_number'] as num?)?.toInt() ?? 0,
  episodeType: json['episode_type'] as String? ?? '',
  productionCode: json['production_code'] as String? ?? '',
  runtime: (json['runtime'] as num?)?.toInt(),
  seasonNumber: (json['season_number'] as num?)?.toInt() ?? 0,
  showId: (json['show_id'] as num?)?.toInt() ?? 0,
  stillPath: json['still_path'] as String?,
);

Map<String, dynamic> _$TvEpisodeSummaryModelToJson(
  TvEpisodeSummaryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'overview': instance.overview,
  'vote_average': instance.voteAverage,
  'vote_count': instance.voteCount,
  'air_date': instance.airDate,
  'episode_number': instance.episodeNumber,
  'episode_type': instance.episodeType,
  'production_code': instance.productionCode,
  'runtime': instance.runtime,
  'season_number': instance.seasonNumber,
  'show_id': instance.showId,
  'still_path': instance.stillPath,
};

TvShowDetailsModel _$TvShowDetailsModelFromJson(
  Map<String, dynamic> json,
) => TvShowDetailsModel(
  adult: json['adult'] as bool? ?? false,
  backdropPath: json['backdrop_path'] as String?,
  createdBy:
      (json['created_by'] as List<dynamic>?)
          ?.map((e) => TvCreatorModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  episodeRunTime:
      (json['episode_run_time'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      [],
  firstAirDate: json['first_air_date'] as String?,
  genres:
      (json['genres'] as List<dynamic>?)
          ?.map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  homepage: json['homepage'] as String?,
  id: (json['id'] as num?)?.toInt(),
  inProduction: json['in_production'] as bool? ?? false,
  languages:
      (json['languages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
  lastAirDate: json['last_air_date'] as String?,
  lastEpisodeToAir: json['last_episode_to_air'] == null
      ? null
      : TvEpisodeSummaryModel.fromJson(
          json['last_episode_to_air'] as Map<String, dynamic>,
        ),
  name: json['name'] as String?,
  nextEpisodeToAir: json['next_episode_to_air'] == null
      ? null
      : TvEpisodeSummaryModel.fromJson(
          json['next_episode_to_air'] as Map<String, dynamic>,
        ),
  networks:
      (json['networks'] as List<dynamic>?)
          ?.map((e) => TvNetworkModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  numberOfEpisodes: (json['number_of_episodes'] as num?)?.toInt() ?? 0,
  numberOfSeasons: (json['number_of_seasons'] as num?)?.toInt() ?? 0,
  originCountry:
      (json['origin_country'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
  originalLanguage: json['original_language'] as String?,
  originalName: json['original_name'] as String?,
  overview: json['overview'] as String?,
  popularity: (json['popularity'] as num?)?.toDouble(),
  posterPath: json['poster_path'] as String?,
  productionCompanies:
      (json['production_companies'] as List<dynamic>?)
          ?.map(
            (e) => ProductionCompanyModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
  productionCountries:
      (json['production_countries'] as List<dynamic>?)
          ?.map(
            (e) => ProductionCountryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
  seasons:
      (json['seasons'] as List<dynamic>?)
          ?.map((e) => TvSeasonModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  softcore: json['softcore'] as bool? ?? false,
  spokenLanguages:
      (json['spoken_languages'] as List<dynamic>?)
          ?.map((e) => SpokenLanguageModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  status: json['status'] as String?,
  tagline: json['tagline'] as String?,
  type: json['type'] as String?,
  voteAverage: (json['vote_average'] as num?)?.toDouble(),
  voteCount: (json['vote_count'] as num?)?.toInt(),
);

Map<String, dynamic> _$TvShowDetailsModelToJson(
  TvShowDetailsModel instance,
) => <String, dynamic>{
  'adult': instance.adult,
  'backdrop_path': instance.backdropPath,
  'created_by': instance.createdBy.map((e) => e.toJson()).toList(),
  'episode_run_time': instance.episodeRunTime,
  'first_air_date': instance.firstAirDate,
  'genres': instance.genres.map((e) => e.toJson()).toList(),
  'homepage': instance.homepage,
  'id': instance.id,
  'in_production': instance.inProduction,
  'languages': instance.languages,
  'last_air_date': instance.lastAirDate,
  'last_episode_to_air': instance.lastEpisodeToAir?.toJson(),
  'name': instance.name,
  'next_episode_to_air': instance.nextEpisodeToAir?.toJson(),
  'networks': instance.networks.map((e) => e.toJson()).toList(),
  'number_of_episodes': instance.numberOfEpisodes,
  'number_of_seasons': instance.numberOfSeasons,
  'origin_country': instance.originCountry,
  'original_language': instance.originalLanguage,
  'original_name': instance.originalName,
  'overview': instance.overview,
  'popularity': instance.popularity,
  'poster_path': instance.posterPath,
  'production_companies': instance.productionCompanies
      .map((e) => e.toJson())
      .toList(),
  'production_countries': instance.productionCountries
      .map((e) => e.toJson())
      .toList(),
  'seasons': instance.seasons.map((e) => e.toJson()).toList(),
  'softcore': instance.softcore,
  'spoken_languages': instance.spokenLanguages.map((e) => e.toJson()).toList(),
  'status': instance.status,
  'tagline': instance.tagline,
  'type': instance.type,
  'vote_average': instance.voteAverage,
  'vote_count': instance.voteCount,
};
