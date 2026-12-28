import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/widgets/details/media_details_attribution_card.dart';
import 'package:popular_movies/core/widgets/details/media_details_chips_section.dart';
import 'package:popular_movies/core/widgets/details/media_details_hero_header.dart';
import 'package:popular_movies/core/widgets/details/media_details_overview_section.dart';
import 'package:popular_movies/core/widgets/details/media_details_view.dart';
import 'package:popular_movies/core/widgets/details/staggered_sections.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/tv_show_details.dart';
import 'bloc/tv_show_details_bloc.dart';
import 'bloc/tv_show_details_event.dart';
import 'bloc/tv_show_details_state.dart';
import 'widgets/tv_show_details_actions_section.dart';
import 'widgets/tv_show_details_attribution_section.dart';
import 'widgets/tv_show_details_stats_section.dart';
import 'widgets/tv_show_seasons_section.dart';

class TvShowDetailsScreen extends StatelessWidget {
  const TvShowDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TvShowDetailsBloc>();
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsView<
      TvShowDetailsBloc,
      TvShowDetails,
      TvShowDetailsState
    >(
      backTooltip: locale.backToTvShows,
      defaultErrorMessage: locale.failedToLoadTvShowDetails,
      includeSeasonsPlaceholder: true,
      includeSecondaryActionPlaceholder: true,
      onRefresh: () => bloc.add(const TvShowDetailsRefreshed()),
      onFavoriteToggled: () => bloc.add(const TvShowDetailsFavoriteToggled()),
      heroBuilder: (context, details) => MediaDetailsHeroHeader(
        title: details.name,
        voteAverage: details.voteAverage,
        voteCount: details.voteCount,
        posterUrl: details.posterUrl,
        backdropUrl: details.backdropUrl,
        year: locale.yearLabel(details.firstAirYear),
        status: locale.mediaLabel(details.status),
        tagline: details.tagline,
        subtitle: CompactNumberFormatter.formatReviewSummary(
          details.voteCount,
          locale.mediaLabel(details.type),
          locale: locale,
        ),
        adult: details.adult,
        fallbackIcon: Icons.live_tv_rounded,
      ),
      sectionsBuilder: (context, details) {
        final dimens = context.dimens;
        final genreLabels = extractGenreNames(details.genres);
        final attributionItems = TvShowDetailsAttributionSection.buildItems(
          context,
          createdBy: details.createdBy,
          networks: details.networks,
          productionCompanies: details.productionCompanies,
          spokenLanguages: details.spokenLanguages,
          originalLanguage: details.originalLanguage,
        );

        return [
          DetailsSection(
            id: AppConstants.detailsSectionChips,
            visible: genreLabels.isNotEmpty,
            child: MediaDetailsChipsSection(labels: genreLabels),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionStats,
            child: TvShowDetailsStatsSection(
              numberOfSeasons: details.numberOfSeasons,
              numberOfEpisodes: details.numberOfEpisodes,
              primaryEpisodeRuntime: details.primaryEpisodeRuntime,
              isRuntimeFromLastEpisode: details.isRuntimeFromLastEpisode,
            ),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionOverview,
            child: MediaDetailsOverviewSection(
              overview: details.overview,
              emptyPlaceholder: locale.noTvOverviewAvailable,
            ),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionSeasons,
            visible: details.hasSeasonsContent,
            child: TvShowSeasonsSection(
              seasons: details.orderedDisplaySeasons,
              isEnded: details.isEnded,
              finaleSeasonNumber: details.finaleSeasonNumber,
              firstAirDate: details.firstAirDate,
              lastAirDate: details.lastAirDate,
              inProduction: details.inProduction,
              lastEpisodeToAir: details.lastEpisodeToAir,
              nextEpisodeToAir: details.nextEpisodeToAir,
            ),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionAttribution,
            visible: attributionItems.isNotEmpty,
            child: MediaDetailsAttributionCard(items: attributionItems),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionActions,
            gapBefore: dimens.dim20,
            child: TvShowDetailsActionsSection(
              tvId: details.id,
              title: details.name,
              homepage: details.homepage,
              watchlistItem: WatchlistMedia(
                id: details.id,
                mediaType: MediaType.tv,
                title: details.name,
                overview: details.overview,
                posterUrl: details.posterUrl,
                backdropUrl: details.backdropUrl,
                releaseDate: details.firstAirDate,
                voteAverage: details.voteAverage,
                voteCount: details.voteCount,
                genres: details.genres,
                originalLanguage: details.originalLanguage,
              ),
            ),
          ),
        ];
      },
    );
  }
}
