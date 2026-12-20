// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginatedResponseModel<T> _$PaginatedResponseModelFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => PaginatedResponseModel<T>(
  page: (json['page'] as num?)?.toInt() ?? 1,
  results:
      (json['results'] as List<dynamic>?)?.map(fromJsonT).toList() ?? const [],
  totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
  totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PaginatedResponseModelToJson<T>(
  PaginatedResponseModel<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'page': instance.page,
  'results': instance.results.map(toJsonT).toList(),
  'total_pages': instance.totalPages,
  'total_results': instance.totalResults,
};
