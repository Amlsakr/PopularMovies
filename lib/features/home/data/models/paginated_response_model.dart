import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'paginated_response_model.g.dart';

@JsonSerializable(genericArgumentFactories: true, fieldRename: FieldRename.snake)
class PaginatedResponseModel<T> extends Equatable {
  const PaginatedResponseModel({
    this.page = 1,
    this.results = const [],
    this.totalPages = 1,
    this.totalResults = 0,
  });

  factory PaginatedResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$PaginatedResponseModelFromJson(json, fromJsonT);

  final int page;
  final List<T> results;
  final int totalPages;
  final int totalResults;

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$PaginatedResponseModelToJson(this, toJsonT);

  @override
  List<Object?> get props => [page, results, totalPages, totalResults];
}
