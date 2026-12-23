// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_token_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestTokenModel _$RequestTokenModelFromJson(Map<String, dynamic> json) =>
    RequestTokenModel(
      success: json['success'] as bool? ?? false,
      requestToken: json['request_token'] as String? ?? '',
      expiresAt: json['expires_at'] as String? ?? '',
    );

Map<String, dynamic> _$RequestTokenModelToJson(RequestTokenModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'request_token': instance.requestToken,
      'expires_at': instance.expiresAt,
    };
