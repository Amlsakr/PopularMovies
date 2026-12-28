import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/app_error_view.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/media_list_card.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../domain/entities/favorite_media.dart';
import 'bloc/favorites_bloc.dart';
import 'bloc/favorites_event.dart';
import 'bloc/favorites_state.dart';
import 'widgets/favorites_empty_view.dart';
import 'widgets/favorites_header.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppAnnotatedRegion(child: Scaffold(body: FavoritesView()));
  }
}

class FavoritesView extends StatefulWidget {
  const FavoritesView({
    super.key,
    this.bottomContentPadding,
    this.onExploreMovies,
    this.onExploreTvShows,
  });

  final double? bottomContentPadding;
  final VoidCallback? onExploreMovies;
  final VoidCallback? onExploreTvShows;

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  final ScrollController _scrollController = ScrollController();
  Locale? _contentLocale;
  bool _isGuestMergeDialogOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_contentLocale != null && _contentLocale != locale) {
      context.read<FavoritesBloc>().add(const FavoritesRefreshed());
    }
    _contentLocale = locale;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _resetScrollPosition() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _openItemDetails(FavoriteMedia item) async {
    if (item.id <= 0) return;
    final path = switch (item.mediaType) {
      MediaType.movie => AppRoutes.movieDetailsPath(item.id),
      MediaType.tv => AppRoutes.tvShowDetailsPath(item.id),
    };
    await context.push(path);
  }

  Future<void> _showGuestMergeDialog(int count) async {
    if (_isGuestMergeDialogOpen || !mounted) return;
    _isGuestMergeDialogOpen = true;
    final bloc = context.read<FavoritesBloc>();
    final locale = AppLocalizations.of(context)!;
    final colors = context.colors;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    try {
      final shouldMerge = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: colorScheme.surface,
          title: Text(
            locale.mergeGuestFavoritesTitle,
            style: typography.largeSemiBold.copyWith(
              color: colors.mirageApprox,
            ),
          ),
          content: Text(
            locale.mergeGuestFavoritesBody(count, locale.integer(count)),
            style: typography.smallRegular.copyWith(
              color: colors.rhinoApprox,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                locale.discard,
                style: typography.smallSemiBold.copyWith(
                  color: colors.mutedText,
                ),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.governorBayApprox,
                foregroundColor: colorScheme.onSecondary,
              ),
              child: Text(locale.merge),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (shouldMerge == true) {
        bloc.add(const FavoritesGuestMergeAccepted());
      } else {
        bloc.add(const FavoritesGuestMergeDiscarded());
      }
    } finally {
      _isGuestMergeDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FavoritesBloc>();
    final locale = AppLocalizations.of(context)!;

    return MultiBlocListener(
      listeners: [
        BlocListener<FavoritesBloc, FavoritesState>(
          listenWhen: (previous, current) =>
              previous.scrollResetNonce != current.scrollResetNonce,
          listener: (_, _) => _resetScrollPosition(),
        ),
        BlocListener<FavoritesBloc, FavoritesState>(
          listenWhen: (previous, current) =>
              previous.pendingGuestMergeCount !=
                  current.pendingGuestMergeCount &&
              current.pendingGuestMergeCount > 0,
          listener: (_, state) =>
              _showGuestMergeDialog(state.pendingGuestMergeCount),
        ),
        BlocListener<FavoritesBloc, FavoritesState>(
          listenWhen: (previous, current) =>
              previous.errorNonce != current.errorNonce &&
              current.errorMessage != null,
          listener: (context, state) {
            final message = state.errorMessage;
            if (message != null) {
              context.showSnack(localizeMessage(message, locale));
            }
          },
        ),
        BlocListener<FavoritesBloc, FavoritesState>(
          listenWhen: (previous, current) =>
              previous.removedNonce != current.removedNonce &&
              current.lastRemovedItem != null,
          listener: (context, state) {
            final removed = state.lastRemovedItem;
            if (removed == null) return;
            final displayTitle = removed.title.isNotEmpty
                ? removed.title
                : locale.notAvailable;
            context.showSnack(
              locale.removedFromFavorites(displayTitle),
              action: SnackBarAction(
                label: locale.undo,
                onPressed: () => bloc.add(FavoritesItemRestored(removed)),
              ),
            );
          },
        ),
      ],
      child: Column(
        children: [
          Entrance(
            offset: const Offset(0, -0.15),
            child: BlocBuilder<FavoritesBloc, FavoritesState>(
              buildWhen: (previous, current) =>
                  previous.selectedMediaType != current.selectedMediaType,
              builder: (context, state) => FavoritesHeader(
                selectedMediaType: state.selectedMediaType,
                onMediaTypeSelected: (mediaType) =>
                    bloc.add(FavoritesMediaTypeChanged(mediaType)),
              ),
            ),
          ),
          Entrance(
            delay: AppConstants.entranceStep,
            offset: const Offset(0, 0.12),
            child: BlocBuilder<FavoritesBloc, FavoritesState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.selectedMediaType != current.selectedMediaType ||
                  previous.movies.length != current.movies.length ||
                  previous.tvShows.length != current.tvShows.length,
              builder: (context, state) => _FavoritesCountHeader(state: state),
            ),
          ),
          Expanded(
            child: Entrance(
              delay: AppConstants.entranceStep * 2,
              offset: const Offset(0, 0.12),
              child: BlocBuilder<FavoritesBloc, FavoritesState>(
                buildWhen: (previous, current) =>
                    previous.status != current.status ||
                    previous.selectedMediaType != current.selectedMediaType ||
                    previous.movies != current.movies ||
                    previous.tvShows != current.tvShows ||
                    previous.errorMessage != current.errorMessage,
                builder: (context, state) =>
                    _buildListBody(context, state, bloc),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    FavoritesState state,
    FavoritesBloc bloc,
  ) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;
    final bottomPadding = widget.bottomContentPadding ?? dimens.dim24;

    if (state.status == FavoritesStatus.initial ||
        state.status == FavoritesStatus.loading) {
      return AppContentConstraint(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            0,
            dimens.dim24,
            bottomPadding,
          ),
          itemCount: AppConstants.favoritesShimmerCount,
          separatorBuilder: (_, _) => SizedBox(height: dimens.dim12),
          itemBuilder: (_, _) => const MediaListCardShimmer(),
        ),
      );
    }

    if (state.status == FavoritesStatus.failure) {
      return AppErrorView(
        errorMessage: state.errorMessage,
        defaultErrorMessage: locale.failedToLoadFavorites,
        onRetry: () => bloc.add(const FavoritesRefreshed()),
      );
    }

    final items = state.visibleItems;
    if (items.isEmpty) {
      final onExplore = switch (state.selectedMediaType) {
        MediaType.movie => widget.onExploreMovies,
        MediaType.tv => widget.onExploreTvShows,
      };
      return FavoritesEmptyView(
        mediaType: state.selectedMediaType,
        onExploreTap: onExplore,
      );
    }

    return AppContentConstraint(
      child: RefreshIndicator(
        onRefresh: () async {
          bloc.add(const FavoritesRefreshed());
          await bloc.stream.firstWhere((next) => !next.isHydrating);
        },
        child: ListView.separated(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            0,
            dimens.dim24,
            bottomPadding,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(height: dimens.dim12),
          itemBuilder: (context, index) {
            final item = items[index];
            final displayTitle = item.title.isNotEmpty
                ? item.title
                : locale.notAvailable;
            return MediaListCard(
              key: ValueKey<String>(
                'favorite_${item.mediaType.name}_${item.id}',
              ),
              mediaType: item.mediaType,
              title: item.title,
              overview: item.overview,
              posterUrl: item.posterUrl,
              releaseYear: item.releaseYear,
              voteAverage: item.voteAverage,
              voteCount: item.voteCount,
              genres: item.genres,
              originalLanguage: item.originalLanguage,
              runtimeMinutes: item.runtimeMinutes,
              seasonsCount: item.seasonsCount,
              isFavorite: true,
              favoriteSemanticLabel: locale.removeFavoriteTitle(displayTitle),
              onTap: () => _openItemDetails(item),
              onFavoriteTap: () => bloc.add(FavoritesItemRemoved(item)),
            );
          },
        ),
      ),
    );
  }
}

class _FavoritesCountHeader extends StatelessWidget {
  const _FavoritesCountHeader({required this.state});

  final FavoritesState state;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    if (state.status == FavoritesStatus.failure) {
      return const SizedBox.shrink();
    }

    final Widget child;
    if (state.status == FavoritesStatus.initial ||
        state.status == FavoritesStatus.loading) {
      child = AppShimmer(
        child: ShimmerBox(
          width: dimens.dim80,
          height: dimens.dim18,
          radius: dimens.dim6,
        ),
      );
    } else {
      final count = state.visibleItems.length;
      if (count == 0) {
        return const SizedBox.shrink();
      }
      child = Text(
        locale.favoritesSavedCount(count, locale.integer(count)),
        style: typography.largeSemiBold.copyWith(
          color: colors.mirageApprox,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    return AppContentConstraint(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          dimens.dim24,
          dimens.dim24,
          dimens.dim24,
          dimens.dim16,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ),
    );
  }
}
