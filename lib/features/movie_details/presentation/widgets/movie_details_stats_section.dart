import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/core/widgets/details/media_details_stats_card.dart';

class MovieDetailsStatsSection extends StatelessWidget {
  const MovieDetailsStatsSection({
    super.key,
    required this.runtime,
    required this.spokenLanguages,
    required this.originalLanguage,
    required this.voteCount,
  });

  final int? runtime;
  final List<SpokenLanguage> spokenLanguages;
  final String originalLanguage;
  final int voteCount;

  @override
  Widget build(BuildContext context) {
    return MediaDetailsStatsCard(
      items: [
        MediaStatItem(
          label: AppString.lengthLabel,
          value: RuntimeFormatter.format(runtime),
          tabular: true,
        ),
        MediaStatItem(
          label: AppString.languageLabel,
          value: resolvePrimaryLanguageLabel(
            spokenLanguages.map((lang) => lang.displayLabel),
            originalLanguage,
          ),
        ),
        MediaStatItem(
          label: AppString.reviewsLabel,
          value: voteCount > 0
              ? CompactNumberFormatter.format(voteCount)
              : AppString.notAvailable,
          tabular: true,
        ),
      ],
    );
  }
}
