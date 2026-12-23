import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';

part 'genre_model.g.dart';

@JsonSerializable()
class GenreModel extends Equatable {
  const GenreModel({this.id = 0, this.name = ''});

  factory GenreModel.fromJson(Map<String, dynamic> json) =>
      _$GenreModelFromJson(json);

  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'name')
  final String name;

  Map<String, dynamic> toJson() => _$GenreModelToJson(this);

  Genre toEntity() => Genre(id: id, name: name.trim());

  @override
  List<Object?> get props => [id, name];
}

@JsonSerializable()
class GenreListResponse extends Equatable {
  const GenreListResponse({this.genres = const []});

  factory GenreListResponse.fromJson(Map<String, dynamic> json) =>
      _$GenreListResponseFromJson(json);

  final List<GenreModel> genres;

  Map<String, dynamic> toJson() => _$GenreListResponseToJson(this);

  @override
  List<Object?> get props => [genres];
}
