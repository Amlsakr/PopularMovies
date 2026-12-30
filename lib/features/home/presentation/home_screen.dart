import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';
import 'package:popular_movies/features/auth/presentation/widgets/auth_sign_in_prompt_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/dimensions/dimens.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/bloc_refresh_helper.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/widgets/account_profile_sheet.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:popular_movies/features/favorites/presentation/favorites_screen.dart';
import 'package:popular_movies/features/watchlist/presentation/watchlist_screen.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import 'bloc/home_bloc.dart';
import 'bloc/home_event.dart';
import 'bloc/home_state.dart';
import 'widgets/home_header.dart';
import 'widgets/home_navigation_bar.dart';
import 'widgets/popular_movies_carousel.dart';
import 'widgets/popular_tv_shows_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Duration _step = AppConstants.entranceStep;

  final ScrollController _moviesScrollController = ScrollController();
  int _selectedNavIndex = 0;
  Locale? _contentLocale;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authCubit = context.read<AuthCubit>();
      if (authCubit.state.isAuthenticated &&
          authCubit.state.account == null) {
        unawaited(authCubit.refreshAccountIfNeeded());
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_contentLocale != null && _contentLocale != locale) {
      _resetMoviesScroll();
      context.read<HomeBloc>().add(const HomeRefreshed());
    }
    _contentLocale = locale;
  }

  @override
  void dispose() {
    _moviesScrollController.dispose();
    super.dispose();
  }

  void _resetMoviesScroll() {
    if (_moviesScrollController.hasClients) {
      _moviesScrollController.jumpTo(0);
    }
  }

  Future<void> _openSearch() async {
    await context.push(AppRoutes.search);
  }

  void _showMessage(String message) => context.showSnack(message);

  Future<void> _openMovieDetails(int movieId) async {
    await context.push(AppRoutes.movieDetailsPath(movieId));
  }

  Future<void> _openTvShowDetails(int tvId) async {
    await context.push(AppRoutes.tvShowDetailsPath(tvId));
  }

  Future<void> _openAllTvShows() async {
    await context.push(AppRoutes.tvShows);
  }

  void _selectNavIndex(int index) {
    if (index == 3) {
      showAccountProfileSheet(context);
      return;
    }
    if (index == 2) {
      final isAuthenticated = context.read<AuthCubit>().state.isAuthenticated;
      if (!isAuthenticated) {
        final locale = AppLocalizations.of(context)!;
        unawaited(
          showSignInPromptDialog(
            context,
            title: locale.watchlistSignInTitle,
            body: locale.watchlistSignInBody,
          ),
        );
        return;
      }
    }
    setState(() => _selectedNavIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final bloc = context.read<HomeBloc>();
    final locale = AppLocalizations.of(context)!;
    final bottomPadding = dimens.dim64 + dimens.dim24 + dimens.dim28;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.account?.id != current.account?.id &&
          current.account != null,
      listener: (context, _) {
        context.read<FavoritesBloc>().add(const FavoritesRefreshed());
        context.read<HomeBloc>().add(const HomeFavoritesSynced());
      },
      child: AppAnnotatedRegion(
        child: Scaffold(
          extendBody: true,
          body: IndexedStack(
            index: switch (_selectedNavIndex) {
              1 => 1,
              2 => 2,
              _ => 0,
            },
            children: [
              _buildHomeBody(
                context: context,
                bloc: bloc,
                locale: locale,
                dimens: dimens,
                bottomPadding: bottomPadding,
              ),
              FavoritesView(
                bottomContentPadding: bottomPadding,
                onExploreMovies: () => _selectNavIndex(0),
                onExploreTvShows: _openAllTvShows,
              ),
              BlocSelector<AuthCubit, AuthState, bool>(
                selector: (authState) => authState.isAuthenticated,
                builder: (context, isAuthenticated) => isAuthenticated
                    ? WatchlistView(
                        bottomContentPadding: bottomPadding,
                        onExploreMovies: () => _selectNavIndex(0),
                        onExploreTvShows: _openAllTvShows,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          bottomNavigationBar: Entrance(
            delay: _step * 5,
            offset: const Offset(0, 0.35),
            child: BlocBuilder<AuthCubit, AuthState>(
              buildWhen: (previous, current) =>
                  previous.isAuthenticated != current.isAuthenticated ||
                  previous.account != current.account,
              builder: (context, authState) => HomeNavigationBar(
                selectedIndex: _selectedNavIndex,
                isAuthenticated: authState.isAuthenticated,
                accountInitial: authState.account?.initial,
                onDestinationSelected: _selectNavIndex,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeBody({
    required BuildContext context,
    required HomeBloc bloc,
    required AppLocalizations locale,
    required Dimens dimens,
    required double bottomPadding,
  }) {
    return MultiBlocListener(
      listeners: [
        BlocListener<HomeBloc, HomeState>(
          listenWhen: (previous, current) =>
              previous.paginationErrorNonce != current.paginationErrorNonce &&
              current.paginationErrorMessage != null,
          listener: (context, state) {
            final message = state.paginationErrorMessage;
            if (message != null) {
              _showMessage(localizeMessage(message, locale));
            }
          },
        ),
        BlocListener<HomeBloc, HomeState>(
          listenWhen: (previous, current) =>
              previous.selectedCategory != current.selectedCategory ||
              previous.selectedGenreId != current.selectedGenreId,
          listener: (_, _) => _resetMoviesScroll(),
        ),
      ],
      child: RefreshIndicator(
        onRefresh: () => waitForBlocRefresh(
          bloc,
          trigger: () => bloc.add(const HomeRefreshed()),
          isInProgress: (next) =>
              next.moviesStatus == HomeLoadStatus.loading ||
              next.tvShowsStatus == HomeLoadStatus.loading,
          isDone: (next) =>
              next.moviesStatus != HomeLoadStatus.loading &&
              next.tvShowsStatus != HomeLoadStatus.loading,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<HomeBloc, HomeState>(
                buildWhen: (previous, current) =>
                    previous.selectedCategory != current.selectedCategory ||
                    previous.genres != current.genres ||
                    previous.selectedGenreId != current.selectedGenreId,
                builder: (context, state) => HomeHeader(
                  selectedCategory: state.selectedCategory,
                  onCategorySelected: (category) =>
                      bloc.add(HomeCategoryChanged(category)),
                  genres: state.genres,
                  selectedGenreId: state.selectedGenreId,
                  onGenreSelected: (genreId) =>
                      bloc.add(HomeGenreSelected(genreId)),
                  onSearchToggle: _openSearch,
                  step: _step,
                ),
              ),
              SizedBox(height: dimens.dim16),
              BlocBuilder<HomeBloc, HomeState>(
                buildWhen: (previous, current) =>
                    previous.selectedCategory != current.selectedCategory ||
                    previous.selectedGenreId != current.selectedGenreId ||
                    previous.moviesStatus != current.moviesStatus ||
                    previous.movies != current.movies ||
                    previous.moviesErrorMessage != current.moviesErrorMessage ||
                    previous.isLoadingMoreMovies !=
                        current.isLoadingMoreMovies ||
                    previous.hasMoreMovies != current.hasMoreMovies,
                builder: (context, state) => PopularMoviesCarousel(
                  scrollController: _moviesScrollController,
                  movies: state.filteredMovies,
                  status: state.moviesStatus,
                  errorMessage: state.moviesErrorMessage,
                  isLoadingMore: state.isLoadingMoreMovies,
                  hasMore: state.hasMoreMovies,
                  onLoadMore: () =>
                      bloc.add(const HomeNextMoviesPageRequested()),
                  onRetry: () => bloc.add(const HomeRefreshed()),
                  onMovieTap: (movie) => _openMovieDetails(movie.id),
                  onFavoriteToggle: (movie) =>
                      bloc.add(HomeFavoriteToggled(movie.id)),
                  favoriteBadgeBuilder: (context, movie) =>
                      BlocSelector<HomeBloc, HomeState, bool>(
                        selector: (s) => s.favoriteMovieIds.contains(movie.id),
                        builder: (context, isFavorite) => FavoriteToggleBadge(
                          isFavorite: isFavorite,
                          onTap: () => bloc.add(HomeFavoriteToggled(movie.id)),
                          size: dimens.dim32,
                          iconSize: dimens.dim18,
                          inactiveColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          semanticLabel: locale.favoriteTitle(movie.title),
                        ),
                      ),
                  baseDelay: _step * 3,
                ),
              ),
              SizedBox(height: dimens.dim20),
              BlocBuilder<HomeBloc, HomeState>(
                buildWhen: (previous, current) =>
                    previous.tvShowsStatus != current.tvShowsStatus ||
                    previous.tvShows != current.tvShows ||
                    previous.tvShowsErrorMessage !=
                        current.tvShowsErrorMessage ||
                    previous.isLoadingMoreTvShows !=
                        current.isLoadingMoreTvShows ||
                    previous.hasMoreTvShows != current.hasMoreTvShows,
                builder: (context, state) => PopularTvShowsSection(
                  shows: state.tvShows,
                  status: state.tvShowsStatus,
                  errorMessage: state.tvShowsErrorMessage,
                  isLoadingMore: state.isLoadingMoreTvShows,
                  hasMore: state.hasMoreTvShows,
                  onLoadMore: () =>
                      bloc.add(const HomeNextTvShowsPageRequested()),
                  onRetry: () => bloc.add(const HomeRefreshed()),
                  onSeeAllTap: _openAllTvShows,
                  onShowTap: (show) => _openTvShowDetails(show.id),
                  onFavoriteToggle: (show) =>
                      bloc.add(HomeTvShowFavoriteToggled(show.id)),
                  favoriteBadgeBuilder: (context, show) =>
                      BlocSelector<HomeBloc, HomeState, bool>(
                        selector: (s) => s.favoriteTvShowIds.contains(show.id),
                        builder: (context, isFavorite) => FavoriteToggleBadge(
                          isFavorite: isFavorite,
                          onTap: () =>
                              bloc.add(HomeTvShowFavoriteToggled(show.id)),
                          size: dimens.dim32,
                          iconSize: dimens.dim18,
                          inactiveColor: context.colors.scrimForeground,
                          semanticLabel: locale.favoriteTitle(show.name),
                        ),
                      ),
                  baseDelay: _step * 4,
                  step: _step,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
