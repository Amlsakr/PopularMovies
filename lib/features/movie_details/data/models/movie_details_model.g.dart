// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BelongsToCollectionModel _$BelongsToCollectionModelFromJson(
  Map<String, dynamic> json,
) => BelongsToCollectionModel(
  id: (json['id'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  posterPath: json['poster_path'] as String?,
  backdropPath: json['backdrop_path'] as String?,
);

Map<String, dynamic> _$BelongsToCollectionModelToJson(
  BelongsToCollectionModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'poster_path': instance.posterPath,
  'backdrop_path': instance.backdropPath,
};

ProductionCompanyModel _$ProductionCompanyModelFromJson(
  Map<String, dynamic> json,
) => ProductionCompanyModel(
  id: (json['id'] as num?)?.toInt() ?? 0,
  logoPath: json['logo_path'] as String?,
  name: json['name'] as String? ?? '',
  originCountry: json['origin_country'] as String? ?? '',
);

Map<String, dynamic> _$ProductionCompanyModelToJson(
  ProductionCompanyModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'logo_path': instance.logoPath,
  'name': instance.name,
  'origin_country': instance.originCountry,
};

ProductionCountryModel _$ProductionCountryModelFromJson(
  Map<String, dynamic> json,
) => ProductionCountryModel(
  iso31661: json['iso_3166_1'] as String? ?? '',
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$ProductionCountryModelToJson(
  ProductionCountryModel instance,
) => <String, dynamic>{'iso_3166_1': instance.iso31661, 'name': instance.name};

SpokenLanguageModel _$SpokenLanguageModelFromJson(Map<String, dynamic> json) =>
    SpokenLanguageModel(
      englishName: json['english_name'] as String? ?? '',
      iso6391: json['iso_639_1'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );

Map<String, dynamic> _$SpokenLanguageModelToJson(
  SpokenLanguageModel instance,
) => <String, dynamic>{
  'english_name': instance.englishName,
  'iso_639_1': instance.iso6391,
  'name': instance.name,
};

MovieDetailsModel _$MovieDetailsModelFromJson(Map<String, dynamic> json) =>
    MovieDetailsModel(
      adult: json['adult'] as bool? ?? false,
      backdropPath: json['backdrop_path'] as String?,
      belongsToCollection: json['belongs_to_collection'] == null
          ? null
          : BelongsToCollectionModel.fromJson(
              json['belongs_to_collection'] as Map<String, dynamic>,
            ),
      budget: (json['budget'] as num?)?.toInt() ?? 0,
      genres:
          (json['genres'] as List<dynamic>?)
              ?.map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      homepage: json['homepage'] as String?,
      id: (json['id'] as num?)?.toInt(),
      imdbId: json['imdb_id'] as String?,
      originCountry:
          (json['origin_country'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      originalLanguage: json['original_language'] as String?,
      originalTitle: json['original_title'] as String?,
      overview: json['overview'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble(),
      posterPath: json['poster_path'] as String?,
      productionCompanies:
          (json['production_companies'] as List<dynamic>?)
              ?.map(
                (e) =>
                    ProductionCompanyModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      productionCountries:
          (json['production_countries'] as List<dynamic>?)
              ?.map(
                (e) =>
                    ProductionCountryModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      releaseDate: json['release_date'] as String?,
      revenue: (json['revenue'] as num?)?.toInt() ?? 0,
      runtime: (json['runtime'] as num?)?.toInt(),
      softcore: json['softcore'] as bool? ?? false,
      spokenLanguages:
          (json['spoken_languages'] as List<dynamic>?)
              ?.map(
                (e) => SpokenLanguageModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      status: json['status'] as String?,
      tagline: json['tagline'] as String?,
      title: json['title'] as String?,
      video: json['video'] as bool? ?? false,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MovieDetailsModelToJson(
  MovieDetailsModel instance,
) => <String, dynamic>{
  'adult': instance.adult,
  'backdrop_path': instance.backdropPath,
  'belongs_to_collection': instance.belongsToCollection?.toJson(),
  'budget': instance.budget,
  'genres': instance.genres.map((e) => e.toJson()).toList(),
  'homepage': instance.homepage,
  'id': instance.id,
  'imdb_id': instance.imdbId,
  'origin_country': instance.originCountry,
  'original_language': instance.originalLanguage,
  'original_title': instance.originalTitle,
  'overview': instance.overview,
  'popularity': instance.popularity,
  'poster_path': instance.posterPath,
  'production_companies': instance.productionCompanies
      .map((e) => e.toJson())
      .toList(),
  'production_countries': instance.productionCountries
      .map((e) => e.toJson())
      .toList(),
  'release_date': instance.releaseDate,
  'revenue': instance.revenue,
  'runtime': instance.runtime,
  'softcore': instance.softcore,
  'spoken_languages': instance.spokenLanguages.map((e) => e.toJson()).toList(),
  'status': instance.status,
  'tagline': instance.tagline,
  'title': instance.title,
  'video': instance.video,
  'vote_average': instance.voteAverage,
  'vote_count': instance.voteCount,
};
