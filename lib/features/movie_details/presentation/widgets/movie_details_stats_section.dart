import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/details/media_details_stats_card.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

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
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsStatsCard(
      items: [
        MediaStatItem(
          label: locale.lengthLabel,
          value: RuntimeFormatter.format(runtime, locale: locale),
          tabular: true,
        ),
        MediaStatItem(
          label: locale.languageLabel,
          value: locale.resolvePrimarySpokenLanguage(
            spokenLanguages,
            originalLanguage,
          ),
        ),
        MediaStatItem(
          label: locale.reviewsLabel,
          value: voteCount > 0
              ? CompactNumberFormatter.format(voteCount, locale: locale)
              : locale.notAvailable,
          tabular: true,
        ),
      ],
    );
  }
}
