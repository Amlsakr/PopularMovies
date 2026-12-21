import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';

import '../../domain/entities/movie_details.dart';

class MovieDetailsGenresSection extends StatelessWidget {
  const MovieDetailsGenresSection({super.key, required this.genres});

  final List<Genre> genres;

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) return const SizedBox.shrink();

    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Wrap(
        spacing: dimens.dim8,
        runSpacing: dimens.dim8,
        children: [
          for (final genre in genres) GenreFilterChip(label: genre.name),
        ],
      ),
    );
  }
}
