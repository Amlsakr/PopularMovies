import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/air_date_formatter.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/details/media_details_section_header.dart';
import 'package:popular_movies/core/widgets/details/media_details_surface_card.dart';

import '../../domain/entities/tv_show_details.dart';

class TvShowSeasonsSection extends StatelessWidget {
  const TvShowSeasonsSection({
    super.key,
    required this.seasons,
    required this.isEnded,
    this.finaleSeasonNumber,
    this.firstAirDate,
    this.lastAirDate,
    this.inProduction = false,
    this.lastEpisodeToAir,
    this.nextEpisodeToAir,
  });

  final List<TvSeason> seasons;
  final bool isEnded;
  final int? finaleSeasonNumber;
  final String? firstAirDate;
  final String? lastAirDate;
  final bool inProduction;
  final TvEpisodeSummary? lastEpisodeToAir;
  final TvEpisodeSummary? nextEpisodeToAir;

  @override
  Widget build(BuildContext context) {
    if (seasons.isEmpty &&
        lastEpisodeToAir == null &&
        nextEpisodeToAir == null) {
      return const SizedBox.shrink();
    }

    final lastEpisode = lastEpisodeToAir;
    final nextEpisode = nextEpisodeToAir;

    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final runRange = AirDateFormatter.formatRunRange(
      firstAirDate: firstAirDate,
      lastAirDate: lastAirDate,
      inProduction: inProduction,
    );

    return MediaDetailsSurfaceCard(
      padding: EdgeInsets.all(dimens.dim16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MediaDetailsSectionHeader(
            icon: Icons.video_library_outlined,
            title: AppString.seasonsHeading,
            trailing: (runRange != null && runRange.isNotEmpty)
                ? Text(
                    runRange,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.xSmallMedium.copyWith(
                      color: colors.rhinoApprox,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                : null,
          ),
          if (seasons.isNotEmpty) ...[
            SizedBox(height: dimens.dim12),
            _SeasonsGrid(
              seasons: seasons,
              finaleSeasonNumber: finaleSeasonNumber,
            ),
          ],
          if (lastEpisode != null) ...[
            SizedBox(height: dimens.dim12),
            _EpisodeSummaryCard(
              episode: lastEpisode,
              badgeLabel: lastEpisode.isFinale
                  ? (isEnded
                        ? AppString.seriesFinaleLabel
                        : AppString.seasonFinaleLabel)
                  : AppString.latestEpisodeLabel,
            ),
          ],
          if (nextEpisode != null) ...[
            SizedBox(height: dimens.dim12),
            _EpisodeSummaryCard(
              episode: nextEpisode,
              badgeLabel: AppString.nextEpisodeLabel,
            ),
          ],
        ],
      ),
    );
  }
}

class _SeasonsGrid extends StatelessWidget {
  const _SeasonsGrid({
    required this.seasons,
    required this.finaleSeasonNumber,
  });

  final List<TvSeason> seasons;
  final int? finaleSeasonNumber;

  bool _showFinaleBadge(TvSeason season) =>
      finaleSeasonNumber != null && season.seasonNumber == finaleSeasonNumber;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = seasons.length == 1
            ? 1
            : (constraints.maxWidth >= AppConstants.seasonsThreeColumnMinWidth
                  ? 3
                  : 2);
        final rows = <Widget>[];

        for (var i = 0; i < seasons.length; i += columnCount) {
          if (i > 0) {
            rows.add(SizedBox(height: dimens.dim8));
          }

          if (columnCount == 1) {
            final season = seasons[i];
            rows.add(
              _SeasonTile(
                season: season,
                showFinaleBadge: _showFinaleBadge(season),
              ),
            );
            continue;
          }

          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < columnCount; col++) ...[
                    if (col > 0) SizedBox(width: dimens.dim8),
                    Expanded(
                      child: (i + col < seasons.length)
                          ? _SeasonTile(
                              season: seasons[i + col],
                              showFinaleBadge: _showFinaleBadge(
                                seasons[i + col],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

String _resolveSeasonTitle(TvSeason season) {
  if (season.name.trim().isNotEmpty) return season.name.trim();
  if (season.seasonNumber == 0) return AppString.specialsLabel;
  return '${AppString.seasonFallbackPrefix}${season.seasonNumber}';
}

String _formatSeasonSubtitle(TvSeason season) {
  final parts = <String>[
    if (season.episodeCount > 0)
      '${season.episodeCount}${season.episodeCount == 1 ? AppString.episodeSingularSuffix : AppString.episodesPluralSuffix}',
    if (AirDateFormatter.formatMonthYear(season.airDate) case final date?) date,
  ];
  return parts.join(AppString.middleDotSeparator);
}

class _SeasonTile extends StatelessWidget {
  const _SeasonTile({required this.season, required this.showFinaleBadge});

  final TvSeason season;
  final bool showFinaleBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final subtitle = _formatSeasonSubtitle(season);
    final hasRating = season.voteAverage >= 0.05;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: dimens.dim74),
      child: MediaDetailsInnerCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _resolveSeasonTitle(season),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.smallSemiBold.copyWith(
                      color: colors.mirageApprox,
                    ),
                  ),
                ),
                if (hasRating) ...[
                  SizedBox(width: dimens.dim4),
                  Text(
                    '${AppString.starPrefix}${CompactNumberFormatter.formatRating(season.voteAverage)}',
                    style: typography.xSmallSemiBold.copyWith(
                      color: colors.governorBayApprox,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
            // Rendered on its own line so it is visible even when the season
            // has a rating (previously the rating always hid it).
            if (showFinaleBadge) ...[
              SizedBox(height: dimens.dim4),
              Text(
                AppString.finaleLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.xSmallSemiBold.copyWith(
                  color: colors.governorBayApprox,
                ),
              ),
            ],
            if (subtitle.isNotEmpty) ...[
              SizedBox(height: dimens.dim4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.xSmallMedium.copyWith(
                  color: colors.rhinoApprox,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatEpisodeBadge(TvEpisodeSummary episode, String badgeLabel) {
  final codeParts = <String>[
    if (episode.seasonNumber > 0)
      '${AppString.seasonShortPrefix}${episode.seasonNumber}'
    else if (episode.episodeNumber > 0)
      AppString.specialsLabel,
    if (episode.episodeNumber > 0)
      '${AppString.episodeShortPrefix}${episode.episodeNumber}',
  ];

  if (codeParts.isEmpty) return badgeLabel;
  return '$badgeLabel${AppString.middleDotSeparator}${codeParts.join(AppString.spaceSeparator)}';
}

String _formatEpisodeMetadata(TvEpisodeSummary episode) {
  final runtimeLabel = RuntimeFormatter.formatOrNull(episode.runtime);
  final airDateLabel = AirDateFormatter.formatFullDate(episode.airDate);
  final parts = <String>[
    if (runtimeLabel != null) runtimeLabel,
    if (airDateLabel != null) airDateLabel,
  ];
  return parts.join(AppString.middleDotSeparator);
}

class _EpisodeSummaryCard extends StatelessWidget {
  const _EpisodeSummaryCard({required this.episode, required this.badgeLabel});

  final TvEpisodeSummary episode;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final rightMeta = _formatEpisodeMetadata(episode);
    final title = episode.name.trim();
    final overview = episode.overview.trim();

    return MediaDetailsInnerCard(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wrap lets the runtime/air-date metadata drop below the badge
          // instead of overflowing on narrow screens / large text scales.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: dimens.dim8,
              runSpacing: dimens.dim2,
              children: [
                Text(
                  _formatEpisodeBadge(episode, badgeLabel),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: typography.xSmallSemiBold.copyWith(
                    color: colors.governorBayApprox,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (rightMeta.isNotEmpty)
                  Text(
                    rightMeta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.xSmallMedium.copyWith(
                      color: colors.rhinoApprox,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          if (title.isNotEmpty) ...[
            SizedBox(height: dimens.dim4),
            Text(
              title,
              style: typography.smallSemiBold.copyWith(
                color: colors.mirageApprox,
              ),
            ),
          ],
          if (overview.isNotEmpty) ...[
            SizedBox(height: dimens.dim4),
            Text(
              overview,
              maxLines: AppConstants.episodeOverviewMaxLines,
              overflow: TextOverflow.ellipsis,
              style: typography.xSmallRegular.copyWith(
                color: colors.rhinoApprox,
                height: AppConstants.bodyLineHeight,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
