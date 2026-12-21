import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';

import '../../domain/entities/movie_details.dart';

class MovieDetailsStatsSection extends StatelessWidget {
  const MovieDetailsStatsSection({super.key, required this.details});

  final MovieDetails details;

  String _formatRuntime(int? runtime) {
    if (runtime == null || runtime <= 0) return AppString.notAvailable;
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    if (hours == 0) return '$minutes${AppString.minutesShort}';
    final paddedMinutes = minutes.toString().padLeft(2, '0');
    return '$hours${AppString.hoursShort} $paddedMinutes${AppString.minutesShort}';
  }

  String _formatLanguage() {
    if (details.spokenLanguages.isNotEmpty) {
      final first = details.spokenLanguages.first;
      if (first.englishName.isNotEmpty) return first.englishName;
      if (first.name.isNotEmpty) return first.name;
    }
    if (details.originalLanguage.isNotEmpty) {
      return details.originalLanguage.toUpperCase();
    }
    return AppString.notAvailable;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: dimens.dim16,
          horizontal: dimens.dim12,
        ),
        decoration: BoxDecoration(
          color: colors.porcelainApprox,
          borderRadius: BorderRadius.circular(dimens.dim18),
          border: Border.all(
            color: colors.outlineVariant.withValues(
              alpha: AppConstants.cardBorderOpacity,
            ),
            width: dimens.dim1,
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _SpecColumn(
                  label: AppString.lengthLabel,
                  value: _formatRuntime(details.runtime),
                  tabular: true,
                ),
              ),
              VerticalDivider(
                width: dimens.dim1,
                thickness: dimens.dim1,
                color: colors.outlineVariant,
              ),
              Expanded(
                child: _SpecColumn(
                  label: AppString.languageLabel,
                  value: _formatLanguage(),
                ),
              ),
              VerticalDivider(
                width: dimens.dim1,
                thickness: dimens.dim1,
                color: colors.outlineVariant,
              ),
              Expanded(
                child: _SpecColumn(
                  label: AppString.reviewsLabel,
                  value: CompactNumberFormatter.format(details.voteCount),
                  tabular: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecColumn extends StatelessWidget {
  const _SpecColumn({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: typography.xSmallMedium.copyWith(
                color: colors.rhinoApprox,
              ),
            ),
          ),
          SizedBox(height: dimens.dim4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: typography.smallSemiBold.copyWith(
                color: colors.mirageApprox,
                fontFeatures: tabular
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
