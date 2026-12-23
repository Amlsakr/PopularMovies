import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'request_token_model.g.dart';

@JsonSerializable()
class RequestTokenModel extends Equatable {
  const RequestTokenModel({
    required this.success,
    required this.requestToken,
    required this.expiresAt,
  });

  @JsonKey(defaultValue: false)
  final bool success;

  @JsonKey(name: 'request_token', defaultValue: '')
  final String requestToken;

  @JsonKey(name: 'expires_at', defaultValue: '')
  final String expiresAt;

  factory RequestTokenModel.fromJson(Map<String, dynamic> json) =>
      _$RequestTokenModelFromJson(json);

  Map<String, dynamic> toJson() => _$RequestTokenModelToJson(this);

  @override
  List<Object?> get props => [success, requestToken, expiresAt];
}
