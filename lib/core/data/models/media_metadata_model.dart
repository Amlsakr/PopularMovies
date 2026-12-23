import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';

part 'media_metadata_model.g.dart';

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

  @JsonKey(name: 'id', defaultValue: 0)
  final int id;

  @JsonKey(name: 'logo_path')
  final String? logoPath;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  @JsonKey(name: 'origin_country', defaultValue: '')
  final String originCountry;

  Map<String, dynamic> toJson() => _$ProductionCompanyModelToJson(this);

  ProductionCompany toEntity() => ProductionCompany(
    id: id,
    name: name.trim(),
    logoUrl: resolveTmdbImageUrl(logoPath),
    originCountry: originCountry.trim(),
  );

  @override
  List<Object?> get props => [id, logoPath, name, originCountry];
}

@JsonSerializable()
class ProductionCountryModel extends Equatable {
  const ProductionCountryModel({this.iso31661 = '', this.name = ''});

  factory ProductionCountryModel.fromJson(Map<String, dynamic> json) =>
      _$ProductionCountryModelFromJson(json);

  @JsonKey(name: 'iso_3166_1', defaultValue: '')
  final String iso31661;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  Map<String, dynamic> toJson() => _$ProductionCountryModelToJson(this);

  ProductionCountry toEntity() =>
      ProductionCountry(iso31661: iso31661.trim(), name: name.trim());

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

  @JsonKey(name: 'english_name', defaultValue: '')
  final String englishName;

  @JsonKey(name: 'iso_639_1', defaultValue: '')
  final String iso6391;

  @JsonKey(name: 'name', defaultValue: '')
  final String name;

  Map<String, dynamic> toJson() => _$SpokenLanguageModelToJson(this);

  SpokenLanguage toEntity() => SpokenLanguage(
    englishName: englishName.trim(),
    iso6391: iso6391.trim(),
    name: name.trim(),
  );

  @override
  List<Object?> get props => [englishName, iso6391, name];
}
