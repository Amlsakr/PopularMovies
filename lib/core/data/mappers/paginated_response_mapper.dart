import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';

extension PaginatedResponseModelMapper<T> on PaginatedResponseModel<T> {
  PaginatedResult<R> toEntity<R>(R Function(T item) mapper) =>
      PaginatedResult<R>(
        items: results.map(mapper).toList(growable: false),
        page: page,
        totalPages: totalPages,
        totalResults: totalResults,
      );
}
