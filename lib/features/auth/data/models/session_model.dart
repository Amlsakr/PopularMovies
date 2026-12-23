import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_model.g.dart';

@JsonSerializable()
class SessionModel extends Equatable {
  const SessionModel({required this.success, required this.sessionId});

  @JsonKey(defaultValue: false)
  final bool success;

  @JsonKey(name: 'session_id', defaultValue: '')
  final String sessionId;

  factory SessionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionModelFromJson(json);

  Map<String, dynamic> toJson() => _$SessionModelToJson(this);

  @override
  List<Object?> get props => [success, sessionId];
}
