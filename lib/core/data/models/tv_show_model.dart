import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tv_show_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TvShowModel extends Equatable {
  const TvShowModel({
    this.adult = false,
    this.backdropPath,
    this.id,
    this.name,
    this.originalLanguage,
    this.originalName,
    this.overview,
    this.posterPath,
    this.mediaType,
    this.genreIds = const [],
    this.popularity,
    this.firstAirDate,
    this.voteAverage,
    this.voteCount,
    this.originCountry = const [],
  });

  factory TvShowModel.fromJson(Map<String, dynamic> json) =>
      _$TvShowModelFromJson(json);

  final bool adult;
  final String? backdropPath;
  final int? id;
  final String? name;
  final String? originalLanguage;
  final String? originalName;
  final String? overview;
  final String? posterPath;
  final String? mediaType;
  final List<int> genreIds;
  final double? popularity;
  final String? firstAirDate;
  final double? voteAverage;
  final int? voteCount;
  final List<String> originCountry;

  Map<String, dynamic> toJson() => _$TvShowModelToJson(this);

  TvShowModel copyWith({
    bool? adult,
    String? backdropPath,
    int? id,
    String? name,
    String? originalLanguage,
    String? originalName,
    String? overview,
    String? posterPath,
    String? mediaType,
    List<int>? genreIds,
    double? popularity,
    String? firstAirDate,
    double? voteAverage,
    int? voteCount,
    List<String>? originCountry,
  }) => TvShowModel(
    adult: adult ?? this.adult,
    backdropPath: backdropPath ?? this.backdropPath,
    id: id ?? this.id,
    name: name ?? this.name,
    originalLanguage: originalLanguage ?? this.originalLanguage,
    originalName: originalName ?? this.originalName,
    overview: overview ?? this.overview,
    posterPath: posterPath ?? this.posterPath,
    mediaType: mediaType ?? this.mediaType,
    genreIds: genreIds ?? this.genreIds,
    popularity: popularity ?? this.popularity,
    firstAirDate: firstAirDate ?? this.firstAirDate,
    voteAverage: voteAverage ?? this.voteAverage,
    voteCount: voteCount ?? this.voteCount,
    originCountry: originCountry ?? this.originCountry,
  );

  @override
  List<Object?> get props => [
    adult,
    backdropPath,
    id,
    name,
    originalLanguage,
    originalName,
    overview,
    posterPath,
    mediaType,
    genreIds,
    popularity,
    firstAirDate,
    voteAverage,
    voteCount,
    originCountry,
  ];
}
