import 'package:flutter/material.dart';

import '../../domain/entities/movie.dart';
import 'home_poster_card.dart';

class PopularMovieCard extends StatelessWidget {
  const PopularMovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.useAccentShadow = false,
    this.favoriteBadgeBuilder,
  });

  final Movie movie;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool useAccentShadow;
  final WidgetBuilder? favoriteBadgeBuilder;

  @override
  Widget build(BuildContext context) {
    return HomePosterCard(
      imageUrl: movie.posterUrl,
      title: movie.title,
      voteAverage: movie.voteAverage,
      isFavorite: isFavorite,
      onTap: onTap,
      onFavoriteTap: onFavoriteTap,
      placeholderIcon: Icons.movie_outlined,
      useAccentShadow: useAccentShadow,
      favoriteBadgeBuilder: favoriteBadgeBuilder,
    );
  }
}
