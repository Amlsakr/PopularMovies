import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/core/widgets/details/media_details_attribution_card.dart';
import 'package:popular_movies/core/widgets/details/media_details_chips_section.dart';
import 'package:popular_movies/core/widgets/details/media_details_hero_header.dart';
import 'package:popular_movies/core/widgets/details/media_details_overview_section.dart';
import 'package:popular_movies/core/widgets/details/media_details_view.dart';
import 'package:popular_movies/core/widgets/details/staggered_sections.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/movie_details.dart';
import 'bloc/movie_details_bloc.dart';
import 'bloc/movie_details_event.dart';
import 'bloc/movie_details_state.dart';
import 'widgets/movie_details_actions_section.dart';
import 'widgets/movie_details_attribution_section.dart';
import 'widgets/movie_details_stats_section.dart';

class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MovieDetailsBloc>();
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsView<MovieDetailsBloc, MovieDetails, MovieDetailsState>(
      backTooltip: locale.backToMovies,
      defaultErrorMessage: locale.failedToLoadMovieDetails,
      onRefresh: () => bloc.add(const MovieDetailsRefreshed()),
      onFavoriteToggled: () => bloc.add(const MovieDetailsFavoriteToggled()),
      heroBuilder: (context, details) => MediaDetailsHeroHeader(
        title: details.title,
        voteAverage: details.voteAverage,
        voteCount: details.voteCount,
        posterUrl: details.posterUrl,
        backdropUrl: details.backdropUrl,
        year: locale.yearLabel(details.releaseYear),
        status: locale.mediaLabel(details.status),
        tagline: details.tagline,
        adult: details.adult,
        fallbackIcon: Icons.movie_outlined,
      ),
      sectionsBuilder: (context, details) {
        final dimens = context.dimens;
        final genreLabels = extractGenreNames(details.genres);
        final attributionItems = MovieDetailsAttributionSection.buildItems(
          context,
          collectionName: details.belongsToCollection?.name,
          productionCompanies: details.productionCompanies,
        );

        return [
          DetailsSection(
            id: AppConstants.detailsSectionChips,
            visible: genreLabels.isNotEmpty,
            child: MediaDetailsChipsSection(labels: genreLabels),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionStats,
            child: MovieDetailsStatsSection(
              runtime: details.runtime,
              spokenLanguages: details.spokenLanguages,
              originalLanguage: details.originalLanguage,
              voteCount: details.voteCount,
            ),
          ),
          DetailsSection(
            id: AppConstants.detailsSectionOverview,
            child: MediaDetailsOverviewSection(
              overview: details.overview,
              emptyPlaceholder: locale.noOverviewAvailable,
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
            child: MovieDetailsActionsSection(
              movieId: details.id,
              title: details.title,
              homepage: details.homepage,
              watchlistItem: WatchlistMedia(
                id: details.id,
                mediaType: MediaType.movie,
                title: details.title,
                overview: details.overview,
                posterUrl: details.posterUrl,
                backdropUrl: details.backdropUrl,
                releaseDate: details.releaseDate,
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
