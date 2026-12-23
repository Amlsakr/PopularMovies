import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tmdb_account_model.g.dart';

@JsonSerializable(explicitToJson: true)
class TmdbAccountModel extends Equatable {
  const TmdbAccountModel({
    required this.id,
    required this.username,
    required this.name,
    this.avatar,
  });

  @JsonKey(defaultValue: 0)
  final int id;

  @JsonKey(defaultValue: '')
  final String username;

  @JsonKey(defaultValue: '')
  final String name;

  final TmdbAccountAvatarWrapperModel? avatar;

  factory TmdbAccountModel.fromJson(Map<String, dynamic> json) =>
      _$TmdbAccountModelFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbAccountModelToJson(this);

  @override
  List<Object?> get props => [id, username, name, avatar];
}

@JsonSerializable(explicitToJson: true)
class TmdbAccountAvatarWrapperModel extends Equatable {
  const TmdbAccountAvatarWrapperModel({this.tmdb});

  final TmdbAvatarDetailModel? tmdb;

  factory TmdbAccountAvatarWrapperModel.fromJson(Map<String, dynamic> json) =>
      _$TmdbAccountAvatarWrapperModelFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbAccountAvatarWrapperModelToJson(this);

  @override
  List<Object?> get props => [tmdb];
}

@JsonSerializable()
class TmdbAvatarDetailModel extends Equatable {
  const TmdbAvatarDetailModel({this.avatarPath});

  @JsonKey(name: 'avatar_path')
  final String? avatarPath;

  factory TmdbAvatarDetailModel.fromJson(Map<String, dynamic> json) =>
      _$TmdbAvatarDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbAvatarDetailModelToJson(this);

  @override
  List<Object?> get props => [avatarPath];
}
