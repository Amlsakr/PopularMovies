import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'genre_model.g.dart';

@JsonSerializable()
class GenreModel extends Equatable {
  const GenreModel({required this.id, required this.name});

  factory GenreModel.fromJson(Map<String, dynamic> json) =>
      _$GenreModelFromJson(json);

  final int id;
  final String name;

  Map<String, dynamic> toJson() => _$GenreModelToJson(this);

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
