import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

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
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = blurred
        ? colors.scrimForeground
        : colorScheme.onSecondary;

    final row = MediaRatingLabel(
      voteAverage: voteAverage,
      voteCount: voteCount,
      iconSize: blurred ? dimens.dim15 : dimens.dim14,
      iconColor: foreground,
      textColor: foreground,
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

class MediaRatingLabel extends StatelessWidget {
  const MediaRatingLabel({
    super.key,
    required this.voteAverage,
    this.voteCount,
    this.iconSize,
    this.iconColor,
    this.textColor,
  });

  final double voteAverage;
  final int? voteCount;
  final double? iconSize;
  final Color? iconColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final typography = context.typography;
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;
    final showRating = voteCount == null || voteCount! > 0;
    final ratingColor = textColor ?? colors.mirageApprox;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: iconSize ?? dimens.dim14,
          color: iconColor ?? colors.governorBayApprox,
        ),
        SizedBox(width: dimens.dim4),
        Flexible(
          child: Text(
            showRating
                ? CompactNumberFormatter.formatRating(voteAverage)
                : locale.notAvailable,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: showRating ? TextDirection.ltr : null,
            style: typography.xSmallSemiBold.copyWith(
              color: ratingColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
