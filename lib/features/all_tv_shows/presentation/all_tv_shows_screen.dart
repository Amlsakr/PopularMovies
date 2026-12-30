import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/bloc_refresh_helper.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/app_error_view.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import 'bloc/tv_shows_bloc.dart';
import 'bloc/tv_shows_event.dart';
import 'bloc/tv_shows_state.dart';
import 'widgets/tv_show_grid_card.dart';
import 'widgets/tv_shows_header.dart';
import 'widgets/tv_shows_section_header.dart';

class TvShowsScreen extends StatefulWidget {
  const TvShowsScreen({super.key});

  @override
  State<TvShowsScreen> createState() => _TvShowsScreenState();
}

class _TvShowsScreenState extends State<TvShowsScreen> {
  final ScrollController _gridScrollController = ScrollController();
  Locale? _contentLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_contentLocale != null && _contentLocale != locale) {
      _resetScrollPosition();
      context.read<TvShowsBloc>().add(const TvShowsRefreshed());
    }
    _contentLocale = locale;
  }

  @override
  void dispose() {
    _gridScrollController.dispose();
    super.dispose();
  }

  void _resetScrollPosition() {
    if (_gridScrollController.hasClients) {
      _gridScrollController.jumpTo(0);
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _openSearch() async {
    await context.push(AppRoutes.search);
  }

  Future<void> _openTvShowDetails(int tvId) async {
    if (tvId <= 0) return;
    await context.push(AppRoutes.tvShowDetailsPath(tvId));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TvShowsBloc>();

    return AppAnnotatedRegion(
      child: Scaffold(
        body: MultiBlocListener(
          listeners: [
            BlocListener<TvShowsBloc, TvShowsState>(
              listenWhen: (previous, current) =>
                  previous.paginationErrorNonce !=
                      current.paginationErrorNonce &&
                  current.paginationErrorMessage != null,
              listener: (context, state) {
                final message = state.paginationErrorMessage;
                if (message != null) {
                  context.showSnack(
                    localizeMessage(message, AppLocalizations.of(context)!),
                  );
                }
              },
            ),
            BlocListener<TvShowsBloc, TvShowsState>(
              listenWhen: (previous, current) =>
                  previous.scrollResetNonce != current.scrollResetNonce,
              listener: (_, _) => _resetScrollPosition(),
            ),
          ],
          child: Column(
            children: [
              Entrance(
                offset: const Offset(0, -0.15),
                child: BlocBuilder<TvShowsBloc, TvShowsState>(
                  buildWhen: (previous, current) =>
                      previous.selectedCategory != current.selectedCategory,
                  builder: (context, state) => TvShowsHeader(
                    selectedCategory: state.selectedCategory,
                    onCategorySelected: (category) =>
                        bloc.add(TvShowsCategoryChanged(category)),
                    onBackTap: _handleBack,
                    onSearchTap: _openSearch,
                  ),
                ),
              ),
              Entrance(
                delay: AppConstants.entranceStep,
                offset: const Offset(0, 0.12),
                child: BlocBuilder<TvShowsBloc, TvShowsState>(
                  buildWhen: (previous, current) =>
                      previous.selectedCategory != current.selectedCategory ||
                      previous.status != current.status ||
                      previous.totalResults != current.totalResults ||
                      previous.shows.length != current.shows.length,
                  builder: (context, state) => TvShowsSectionHeader(
                    selectedCategory: state.selectedCategory,
                    status: state.status,
                    totalResults: state.totalResults,
                    loadedCount: state.shows.length,
                  ),
                ),
              ),
              Expanded(
                child: Entrance(
                  delay: AppConstants.entranceStep * 2,
                  offset: const Offset(0, 0.12),
                  child: BlocBuilder<TvShowsBloc, TvShowsState>(
                    buildWhen: (previous, current) =>
                        previous.status != current.status ||
                        previous.shows != current.shows ||
                        previous.errorMessage != current.errorMessage ||
                        previous.isLoadingMore != current.isLoadingMore ||
                        previous.hasMore != current.hasMore,
                    builder: (context, state) =>
                        _buildGridBody(context, state, bloc),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridBody(
    BuildContext context,
    TvShowsState state,
    TvShowsBloc bloc,
  ) {
    final dimens = context.dimens;
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;

    if (state.status == TvShowsStatus.failure) {
      return AppErrorView(
        errorMessage: state.errorMessage,
        defaultErrorMessage: locale.failedToLoadTvShows,
        onRetry: () => bloc.add(const TvShowsRefreshed()),
      );
    }

    if (state.status == TvShowsStatus.success && state.shows.isEmpty) {
      return AppStatusView(
        icon: Icons.live_tv_rounded,
        iconColor: colors.governorBayApprox,
        message: locale.noTvShowsFound,
        actionLabel: locale.retry,
        onAction: () => bloc.add(const TvShowsRefreshed()),
      );
    }

    return AppContentConstraint(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount =
              constraints.maxWidth >= AppConstants.tabletBreakpoint ? 3 : 2;
          final gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: dimens.dim16,
            mainAxisSpacing: dimens.dim16,
            childAspectRatio: 0.56,
          );
          final padding = EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            dimens.dim4,
            dimens.dim24,
            dimens.dim24,
          );

          if (state.status == TvShowsStatus.initial ||
              state.status == TvShowsStatus.loading) {
            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: padding,
              gridDelegate: gridDelegate,
              itemCount: AppConstants.tvShowsShimmerCount,
              itemBuilder: (_, _) => const TvShowGridCardShimmer(),
            );
          }

          final itemCount =
              state.shows.length + (state.isLoadingMore ? crossAxisCount : 0);

          return RefreshIndicator(
            onRefresh: () => waitForBlocRefresh(
              bloc,
              trigger: () => bloc.add(const TvShowsRefreshed()),
              isInProgress: (next) => next.status == TvShowsStatus.loading,
              isDone: (next) => next.status != TvShowsStatus.loading,
            ),
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification &&
                    notification.metrics.axis == Axis.vertical &&
                    state.hasMore &&
                    !state.isLoadingMore &&
                    notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent -
                            AppConstants.tvShowsPaginationScrollThreshold) {
                  bloc.add(const TvShowsNextPageRequested());
                }
                return false;
              },
              child: GridView.builder(
                controller: _gridScrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding,
                gridDelegate: gridDelegate,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  if (index >= state.shows.length) {
                    return const TvShowGridCardShimmer();
                  }

                  final show = state.shows[index];
                  final displayTitle = show.name.trim().isNotEmpty
                      ? show.name.trim()
                      : locale.notAvailable;
                  return TvShowGridCard(
                    key: ValueKey<int>(show.id),
                    show: show,
                    isFavorite: state.isFavorite(show.id),
                    onTap: () => _openTvShowDetails(show.id),
                    onFavoriteTap: () =>
                        bloc.add(TvShowsFavoriteToggled(show.id)),
                    favoriteBadgeBuilder: (_) =>
                        BlocSelector<TvShowsBloc, TvShowsState, bool>(
                          selector: (s) => s.isFavorite(show.id),
                          builder: (context, isFavorite) => FavoriteToggleBadge(
                            isFavorite: isFavorite,
                            onTap: () =>
                                bloc.add(TvShowsFavoriteToggled(show.id)),
                            size: dimens.dim28,
                            iconSize: dimens.dim15,
                            inactiveColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            switchDuration: AppConstants.iconSwitchDuration,
                            usePressScale: true,
                            semanticLabel: locale.favoriteTitle(displayTitle),
                          ),
                        ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
