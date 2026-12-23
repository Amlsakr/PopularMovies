import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/details/media_details_attribution_card.dart';
import 'package:popular_movies/core/widgets/details/media_details_chips_section.dart';
import 'package:popular_movies/core/widgets/details/media_details_hero_header.dart';
import 'package:popular_movies/core/widgets/details/media_details_overview_section.dart';
import 'package:popular_movies/core/widgets/details/media_details_view.dart';
import 'package:popular_movies/core/widgets/details/staggered_sections.dart';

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

    return MediaDetailsView<MovieDetailsBloc, MovieDetails, MovieDetailsState>(
      backTooltip: AppString.backToMovies,
      defaultErrorMessage: AppString.failedToLoadMovieDetails,
      onRefresh: () => bloc.add(const MovieDetailsRefreshed()),
      onFavoriteToggled: () => bloc.add(const MovieDetailsFavoriteToggled()),
      heroBuilder: (context, details) => MediaDetailsHeroHeader(
        title: details.title,
        voteAverage: details.voteAverage,
        voteCount: details.voteCount,
        posterUrl: details.posterUrl,
        backdropUrl: details.backdropUrl,
        year: details.releaseYear,
        status: details.status,
        tagline: details.tagline,
        adult: details.adult,
        fallbackIcon: Icons.movie_outlined,
      ),
      sectionsBuilder: (context, details) {
        final dimens = context.dimens;
        final genreLabels = [
          for (final genre in details.genres)
            if (genre.name.trim().isNotEmpty) genre.name.trim(),
        ];
        final attributionItems = MovieDetailsAttributionSection.buildItems(
          context,
          collectionName: details.belongsToCollection?.name,
          productionCompanies: details.productionCompanies,
        );

        return [
          DetailsSection(
            id: 'chips',
            visible: genreLabels.isNotEmpty,
            child: MediaDetailsChipsSection(labels: genreLabels),
          ),
          DetailsSection(
            id: 'stats',
            child: MovieDetailsStatsSection(
              runtime: details.runtime,
              spokenLanguages: details.spokenLanguages,
              originalLanguage: details.originalLanguage,
              voteCount: details.voteCount,
            ),
          ),
          DetailsSection(
            id: 'overview',
            child: MediaDetailsOverviewSection(
              overview: details.overview,
              emptyPlaceholder: AppString.noOverviewAvailable,
            ),
          ),
          DetailsSection(
            id: 'attribution',
            visible: attributionItems.isNotEmpty,
            child: MediaDetailsAttributionCard(items: attributionItems),
          ),
          DetailsSection(
            id: 'actions',
            gapBefore: dimens.dim20,
            child: MovieDetailsActionsSection(
              movieId: details.id,
              title: details.title,
              homepage: details.homepage,
            ),
          ),
        ];
      },
    );
  }
}
