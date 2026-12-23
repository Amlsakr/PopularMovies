import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/widgets/account_profile_sheet.dart';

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
  static const Duration _step = Duration(milliseconds: 90);

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _moviesScrollController = ScrollController();
  bool _isSearchOpen = false;
  int _selectedNavIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _moviesScrollController.dispose();
    super.dispose();
  }

  void _resetMoviesScroll() {
    if (_moviesScrollController.hasClients) {
      _moviesScrollController.jumpTo(0);
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearchOpen = !_isSearchOpen;
      if (!_isSearchOpen) {
        _searchController.clear();
        context.read<HomeBloc>().add(const HomeSearchQueryChanged(''));
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openMovieDetails(int movieId) async {
    await context.push(AppRoutes.movieDetailsPath(movieId));
    if (!mounted) return;
    context.read<HomeBloc>().add(const HomeFavoritesSynced());
  }

  Future<void> _openTvShowDetails(int tvId) async {
    await context.push(AppRoutes.tvShowDetailsPath(tvId));
  }

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloc = context.read<HomeBloc>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        body: MultiBlocListener(
          listeners: [
            BlocListener<HomeBloc, HomeState>(
              listenWhen: (previous, current) =>
                  previous.paginationErrorNonce !=
                      current.paginationErrorNonce &&
                  current.paginationErrorMessage != null,
              listener: (context, state) {
                final message = state.paginationErrorMessage;
                if (message != null) {
                  _showMessage(message);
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
            onRefresh: () async {
              bloc.add(const HomeRefreshed());
              await bloc.stream.firstWhere(
                (next) =>
                    next.moviesStatus != HomeLoadStatus.loading &&
                    next.tvShowsStatus != HomeLoadStatus.loading,
              );
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom: dimens.dim64 + dimens.dim24 + dimens.dim28,
              ),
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
                      isSearchOpen: _isSearchOpen,
                      onSearchToggle: _toggleSearch,
                      searchController: _searchController,
                      onSearchChanged: (value) =>
                          bloc.add(HomeSearchQueryChanged(value)),
                      step: _step,
                    ),
                  ),
                  SizedBox(height: dimens.dim16),
                  BlocBuilder<HomeBloc, HomeState>(
                    buildWhen: (previous, current) =>
                        previous.selectedCategory != current.selectedCategory ||
                        previous.selectedGenreId != current.selectedGenreId ||
                        previous.searchQuery != current.searchQuery ||
                        previous.moviesStatus != current.moviesStatus ||
                        previous.movies != current.movies ||
                        previous.moviesErrorMessage !=
                            current.moviesErrorMessage ||
                        previous.isLoadingMoreMovies !=
                            current.isLoadingMoreMovies ||
                        previous.hasMoreMovies != current.hasMoreMovies ||
                        previous.favoriteMovieIds != current.favoriteMovieIds,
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
                      favoriteIds: state.favoriteMovieIds,
                      onMovieTap: (movie) => _openMovieDetails(movie.id),
                      onFavoriteToggle: (movie) =>
                          bloc.add(HomeFavoriteToggled(movie.id)),
                      baseDelay: _step * 3,
                      step: _step,
                    ),
                  ),
                  SizedBox(height: dimens.dim16),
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
                      onSeeAllTap: () =>
                          _showMessage(AppString.seeAllTvShowsComingSoon),
                      onShowTap: (show) => _openTvShowDetails(show.id),
                      baseDelay: _step * 4,
                      step: _step,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
              onDestinationSelected: (index) {
                if (index == 3) {
                  showAccountProfileSheet(context);
                  return;
                }
                setState(() => _selectedNavIndex = index);
              },
            ),
          ),
        ),
      ),
    );
  }
}
