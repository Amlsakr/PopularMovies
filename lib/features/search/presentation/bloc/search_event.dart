import 'package:equatable/equatable.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/entities/search_result_item.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

final class SearchStarted extends SearchEvent {
  const SearchStarted({this.initialQuery = ''});

  final String initialQuery;

  @override
  List<Object?> get props => [initialQuery];
}

final class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class SearchSubmitted extends SearchEvent {
  const SearchSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class SearchMediaTypeChanged extends SearchEvent {
  const SearchMediaTypeChanged(this.mediaType);

  final SearchMediaType mediaType;

  @override
  List<Object?> get props => [mediaType];
}

final class SearchYearChanged extends SearchEvent {
  const SearchYearChanged(this.year);

  /// `null` represents "Any Year".
  final int? year;

  @override
  List<Object?> get props => [year];
}

final class SearchFiltersReset extends SearchEvent {
  const SearchFiltersReset();
}

final class SearchNextPageRequested extends SearchEvent {
  const SearchNextPageRequested();
}

final class SearchRefreshed extends SearchEvent {
  const SearchRefreshed();
}

final class SearchFavoriteToggled extends SearchEvent {
  const SearchFavoriteToggled(this.item);

  final SearchResultItem item;

  @override
  List<Object?> get props => [item];
}

final class SearchFavoritesSynced extends SearchEvent {
  const SearchFavoritesSynced();
}

final class SearchDebouncedQueryTriggered extends SearchEvent {
  const SearchDebouncedQueryTriggered(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

