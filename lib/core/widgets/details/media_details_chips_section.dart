import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';

class MediaDetailsChipsSection extends StatelessWidget {
  const MediaDetailsChipsSection({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final visibleLabels = labels
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
    if (visibleLabels.isEmpty) return const SizedBox.shrink();

    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Wrap(
        spacing: dimens.dim8,
        runSpacing: dimens.dim8,
        children: [
          for (final label in visibleLabels) GenreFilterChip(label: label),
        ],
      ),
    );
  }
}
