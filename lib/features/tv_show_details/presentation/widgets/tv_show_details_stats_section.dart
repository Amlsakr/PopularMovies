import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/details/media_details_stats_card.dart';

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
    final runtimeLabel = isRuntimeFromLastEpisode
        ? AppString.latestRunLabel
        : AppString.episodeRunLabel;

    return MediaDetailsStatsCard(
      items: [
        MediaStatItem(
          label: AppString.seasonsLabel,
          value: CompactNumberFormatter.formatPositiveInt(numberOfSeasons),
          tabular: true,
        ),
        MediaStatItem(
          label: AppString.episodesLabel,
          value: CompactNumberFormatter.formatPositiveInt(numberOfEpisodes),
          tabular: true,
        ),
        MediaStatItem(
          label: runtimeLabel,
          value: RuntimeFormatter.format(primaryEpisodeRuntime),
          tabular: true,
        ),
      ],
    );
  }
}
