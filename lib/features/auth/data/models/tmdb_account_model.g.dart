// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tmdb_account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TmdbAccountModel _$TmdbAccountModelFromJson(Map<String, dynamic> json) =>
    TmdbAccountModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username'] as String? ?? '',
      name: json['name'] as String? ?? '',
      avatar: json['avatar'] == null
          ? null
          : TmdbAccountAvatarWrapperModel.fromJson(
              json['avatar'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$TmdbAccountModelToJson(TmdbAccountModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'username': instance.username,
      'name': instance.name,
      'avatar': instance.avatar?.toJson(),
    };

TmdbAccountAvatarWrapperModel _$TmdbAccountAvatarWrapperModelFromJson(
  Map<String, dynamic> json,
) => TmdbAccountAvatarWrapperModel(
  tmdb: json['tmdb'] == null
      ? null
      : TmdbAvatarDetailModel.fromJson(json['tmdb'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TmdbAccountAvatarWrapperModelToJson(
  TmdbAccountAvatarWrapperModel instance,
) => <String, dynamic>{'tmdb': instance.tmdb?.toJson()};

TmdbAvatarDetailModel _$TmdbAvatarDetailModelFromJson(
  Map<String, dynamic> json,
) => TmdbAvatarDetailModel(avatarPath: json['avatar_path'] as String?);

Map<String, dynamic> _$TmdbAvatarDetailModelToJson(
  TmdbAvatarDetailModel instance,
) => <String, dynamic>{'avatar_path': instance.avatarPath};
