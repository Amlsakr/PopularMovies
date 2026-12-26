import 'package:flutter/material.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/details/media_details_stats_card.dart';

import '../../../../l10n/app_localizations.dart';

class TvShowDetailsStatsSection extends StatelessWidget {
  const TvShowDetailsStatsSection({
    super.key,
    required this.numberOfSeasons,
    required this.numberOfEpisodes,
    required this.primaryEpisodeRuntime,
    required this.isRuntimeFromLastEpisode,
  });

  final int numberOfSeasons;
  final int numberOfEpisodes;
  final int? primaryEpisodeRuntime;
  final bool isRuntimeFromLastEpisode;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final runtimeLabel = isRuntimeFromLastEpisode
        ? locale.latestRunLabel
        : locale.episodeRunLabel;

    return MediaDetailsStatsCard(
      items: [
        MediaStatItem(
          label: locale.seasonsLabel,
          value: CompactNumberFormatter.formatPositiveInt(
            numberOfSeasons,
            locale: locale,
          ),
          tabular: true,
        ),
        MediaStatItem(
          label: locale.episodesLabel,
          value: CompactNumberFormatter.formatPositiveInt(
            numberOfEpisodes,
            locale: locale,
          ),
          tabular: true,
        ),
        MediaStatItem(
          label: runtimeLabel,
          value: RuntimeFormatter.format(primaryEpisodeRuntime, locale: locale),
          tabular: true,
        ),
      ],
    );
  }
}
