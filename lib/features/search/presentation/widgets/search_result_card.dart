import 'package:flutter/material.dart';
import 'package:popular_movies/core/widgets/media_list_card.dart';

import '../../domain/entities/search_result_item.dart';

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.favoriteBadgeBuilder,
  });

  final SearchResultItem item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final WidgetBuilder? favoriteBadgeBuilder;

  @override
  Widget build(BuildContext context) {
    return MediaListCard(
      mediaType: item.mediaType,
      title: item.title,
      overview: item.overview,
      posterUrl: item.posterUrl,
      releaseYear: item.releaseYear,
      voteAverage: item.voteAverage,
      voteCount: item.voteCount,
      genres: item.genres,
      originalLanguage: item.originalLanguage,
      runtimeMinutes: item.runtimeMinutes,
      seasonsCount: item.seasonsCount,
      isFavorite: isFavorite,
      onTap: onTap,
      onFavoriteTap: onFavoriteTap,
      favoriteBadgeBuilder: favoriteBadgeBuilder,
    );
  }
}

class SearchResultCardShimmer extends StatelessWidget {
  const SearchResultCardShimmer({super.key});

  @override
  Widget build(BuildContext context) => const MediaListCardShimmer();
}
