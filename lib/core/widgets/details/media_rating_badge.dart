import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';

class MediaRatingBadge extends StatelessWidget {
  const MediaRatingBadge({
    super.key,
    required this.voteAverage,
    this.voteCount,
    this.blurred = false,
  });

  final double voteAverage;
  final int? voteCount;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final showRating = voteCount == null || voteCount! > 0;
    final ratingLabel = showRating
        ? CompactNumberFormatter.formatRating(voteAverage)
        : AppString.notAvailable;
    final foreground = blurred
        ? colorScheme.onPrimary
        : colorScheme.onSecondary;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: blurred ? dimens.dim15 : dimens.dim14,
          color: foreground,
        ),
        SizedBox(width: dimens.dim4),
        Text(
          ratingLabel,
          style: typography.xSmallSemiBold.copyWith(
            color: foreground,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

    if (blurred) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(dimens.dim32),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppConstants.glassBlurSigma,
            sigmaY: AppConstants.glassBlurSigma,
          ),
          child: Container(
            color: colors.badgeScrim,
            padding: EdgeInsets.symmetric(
              horizontal: dimens.dim12,
              vertical: dimens.dim4,
            ),
            child: row,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim12,
        vertical: dimens.dim4,
      ),
      decoration: BoxDecoration(
        color: colors.governorBayApprox,
        borderRadius: BorderRadius.circular(dimens.dim32),
      ),
      child: row,
    );
  }
}
