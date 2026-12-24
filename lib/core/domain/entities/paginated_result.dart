import 'package:equatable/equatable.dart';

class PaginatedResult<T> extends Equatable {
  const PaginatedResult({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalResults,
  });

  final List<T> items;
  final int page;
  final int totalPages;
  final int totalResults;

  bool get hasMore => page < totalPages;
  int get nextPage => page + 1;
  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items, page, totalPages, totalResults];
}
