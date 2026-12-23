// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_metadata_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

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
