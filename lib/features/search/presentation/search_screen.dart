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
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/search_media_type.dart';
import '../domain/entities/search_result_item.dart';
import 'bloc/search_bloc.dart';
import 'bloc/search_event.dart';
import 'bloc/search_state.dart';
import 'widgets/search_empty_view.dart';
import 'widgets/search_header.dart';
import 'widgets/search_result_card.dart';
import 'widgets/search_results_header.dart';
import 'widgets/search_year_picker_dialog.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _resultsScrollController = ScrollController();
  Locale? _contentLocale;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<SearchBloc>().state.query;
    if (initialQuery.isNotEmpty) {
      _searchController.text = initialQuery;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_contentLocale != null && _contentLocale != locale) {
      final bloc = context.read<SearchBloc>();
      if (bloc.state.status != SearchStatus.initial) {
        bloc.add(const SearchRefreshed());
      }
    }
    _contentLocale = locale;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _resultsScrollController.dispose();
    super.dispose();
  }

  void _resetScrollPosition() {
    if (_resultsScrollController.hasClients) {
      _resultsScrollController.jumpTo(0);
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _handleClearSearch() {
    _searchController.clear();
    context.read<SearchBloc>().add(const SearchSubmitted(''));
  }

  Future<void> _handleOpenYearPicker(int? currentSelectedYear) async {
    _searchFocusNode.unfocus();
    final selection = await showSearchYearPickerDialog(
      context,
      selectedYear: currentSelectedYear,
    );
    if (!mounted || selection == null) return;
    final bloc = context.read<SearchBloc>();
    switch (selection) {
      case SearchYearCleared():
        bloc.add(const SearchYearChanged(null));
      case SearchYearPicked(:final year):
        bloc.add(SearchYearChanged(year));
    }
  }

  void _showMessage(String message) => context.showSnack(message);

  Future<void> _openResultDetails(SearchResultItem item) async {
    if (item.id <= 0) return;
    _searchFocusNode.unfocus();
    final path = switch (item.mediaType) {
      SearchMediaType.movie => AppRoutes.movieDetailsPath(item.id),
      SearchMediaType.tv => AppRoutes.tvShowDetailsPath(item.id),
    };
    await context.push(path);
    if (!mounted) return;
    context.read<SearchBloc>().add(const SearchFavoritesSynced());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SearchBloc>();

    return AppAnnotatedRegion(
      child: Scaffold(
        body: MultiBlocListener(
          listeners: [
            BlocListener<SearchBloc, SearchState>(
              listenWhen: (previous, current) =>
                  previous.paginationErrorNonce !=
                      current.paginationErrorNonce &&
                  current.paginationErrorMessage != null,
              listener: (context, state) {
                final message = state.paginationErrorMessage;
                if (message != null) {
                  _showMessage(
                    localizeMessage(message, AppLocalizations.of(context)!),
                  );
                }
              },
            ),
            BlocListener<SearchBloc, SearchState>(
              listenWhen: (previous, current) =>
                  previous.scrollResetNonce != current.scrollResetNonce,
              listener: (_, _) => _resetScrollPosition(),
            ),
            BlocListener<SearchBloc, SearchState>(
              listenWhen: (previous, current) =>
                  previous.inputResetNonce != current.inputResetNonce,
              listener: (_, _) {
                if (_searchController.text.isNotEmpty) {
                  _searchController.clear();
                }
              },
            ),
          ],
          child: Column(
            children: [
              Entrance(
                offset: const Offset(0, -0.15),
                child: BlocBuilder<SearchBloc, SearchState>(
                  buildWhen: (previous, current) =>
                      previous.selectedMediaType != current.selectedMediaType ||
                      previous.selectedYear != current.selectedYear,
                  builder: (context, state) => SearchHeader(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    selectedMediaType: state.selectedMediaType,
                    selectedYear: state.selectedYear,
                    onBackTap: _handleBack,
                    onQueryChanged: (query) =>
                        bloc.add(SearchQueryChanged(query)),
                    onQuerySubmitted: (query) =>
                        bloc.add(SearchSubmitted(query)),
                    onClearTap: _handleClearSearch,
                    onMediaTypeSelected: (mediaType) =>
                        bloc.add(SearchMediaTypeChanged(mediaType)),
                    onYearTap: () => _handleOpenYearPicker(state.selectedYear),
                  ),
                ),
              ),
              Entrance(
                delay: AppConstants.entranceStep,
                offset: const Offset(0, 0.12),
                child: BlocBuilder<SearchBloc, SearchState>(
                  buildWhen: (previous, current) =>
                      previous.status != current.status ||
                      previous.totalResults != current.totalResults ||
                      previous.hasActiveFilters != current.hasActiveFilters,
                  builder: (context, state) => SearchResultsHeader(
                    status: state.status,
                    totalResults: state.totalResults,
                    hasActiveFilters: state.hasActiveFilters,
                    onResetTap: () => bloc.add(const SearchFiltersReset()),
                  ),
                ),
              ),
              Expanded(
                child: Entrance(
                  delay: AppConstants.entranceStep * 2,
                  offset: const Offset(0, 0.12),
                  child: BlocBuilder<SearchBloc, SearchState>(
                    buildWhen: (previous, current) =>
                        previous.status != current.status ||
                        previous.results != current.results ||
                        previous.errorMessage != current.errorMessage ||
                        previous.isLoadingMore != current.isLoadingMore ||
                        previous.hasMore != current.hasMore ||
                        previous.hasActiveFilters != current.hasActiveFilters,
                    builder: (context, state) =>
                        _buildResultsBody(context, state, bloc),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsBody(
    BuildContext context,
    SearchState state,
    SearchBloc bloc,
  ) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;
    if (state.status == SearchStatus.initial ||
        state.status == SearchStatus.loading) {
      return AppContentConstraint(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            dimens.dim4,
            dimens.dim24,
            dimens.dim24,
          ),
          itemCount: AppConstants.searchShimmerCount,
          separatorBuilder: (_, _) => SizedBox(height: dimens.dim12),
          itemBuilder: (_, _) => const SearchResultCardShimmer(),
        ),
      );
    }

    if (state.status == SearchStatus.failure) {
      return AppErrorView(
        errorMessage: state.errorMessage,
        defaultErrorMessage: locale.failedToLoadSearchResults,
        onRetry: () => bloc.add(const SearchRefreshed()),
      );
    }

    if (state.results.isEmpty) {
      return SearchEmptyView(
        hasActiveFilters: state.hasActiveFilters,
        onResetTap: () => bloc.add(const SearchFiltersReset()),
      );
    }

    final itemCount = state.results.length + (state.isLoadingMore ? 1 : 0);

    return AppContentConstraint(
      child: RefreshIndicator(
        onRefresh: () => waitForBlocRefresh(
          bloc,
          trigger: () => bloc.add(const SearchRefreshed()),
          isInProgress: (next) => next.status == SearchStatus.loading,
          isDone: (next) => next.status != SearchStatus.loading,
        ),
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollUpdateNotification &&
                notification.metrics.axis == Axis.vertical &&
                state.hasMore &&
                !state.isLoadingMore &&
                notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent -
                        AppConstants.searchPaginationScrollThreshold) {
              bloc.add(const SearchNextPageRequested());
            }
            return false;
          },
          child: ListView.separated(
            controller: _resultsScrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsetsDirectional.fromSTEB(
              dimens.dim24,
              dimens.dim4,
              dimens.dim24,
              dimens.dim24,
            ),
            itemCount: itemCount,
            separatorBuilder: (_, _) => SizedBox(height: dimens.dim12),
            itemBuilder: (context, index) {
              if (index >= state.results.length) {
                return const SearchResultCardShimmer();
              }

              final item = state.results[index];
              return SearchResultCard(
                key: ValueKey<String>('${item.mediaType.name}_${item.id}'),
                item: item,
                isFavorite: state.isFavorite(item),
                onTap: () => _openResultDetails(item),
                onFavoriteTap: () => bloc.add(SearchFavoriteToggled(item)),
                favoriteBadgeBuilder: (_) =>
                    BlocSelector<SearchBloc, SearchState, bool>(
                      selector: (s) => s.isFavorite(item),
                      builder: (context, isFavorite) => FavoriteToggleBadge(
                        isFavorite: isFavorite,
                        onTap: () => bloc.add(SearchFavoriteToggled(item)),
                        size: dimens.dim28,
                        iconSize: dimens.dim15,
                        switchDuration: AppConstants.iconSwitchDuration,
                        usePressScale: true,
                        semanticLabel: locale.favoriteTitle(item.title),
                      ),
                    ),
              );
            },
          ),
        ),
      ),
    );
  }
}
