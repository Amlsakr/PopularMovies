import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';

class MediaRatingBadge extends StatelessWidget {
  const MediaRatingBadge({
    super.key,
    required this.voteAverage,
    required this.voteCount,
  });

  final double voteAverage;
  final int voteCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final ratingLabel = voteCount > 0
        ? CompactNumberFormatter.formatRating(voteAverage)
        : AppString.notAvailable;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim12,
        vertical: dimens.dim4,
      ),
      decoration: BoxDecoration(
        color: colors.governorBayApprox,
        borderRadius: BorderRadius.circular(dimens.dim32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: dimens.dim14,
            color: colorScheme.onSecondary,
          ),
          SizedBox(width: dimens.dim4),
          Text(
            ratingLabel,
            style: typography.xSmallSemiBold.copyWith(
              color: colorScheme.onSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
