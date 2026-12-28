import 'dart:async';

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
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/media_collection_count_header.dart';
import 'package:popular_movies/core/widgets/media_list_card.dart';
import 'package:popular_movies/core/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../domain/entities/watchlist_media.dart';
import 'cubit/watchlist_cubit.dart';
import 'cubit/watchlist_state.dart';
import 'widgets/watchlist_empty_view.dart';
import 'widgets/watchlist_header.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return AppAnnotatedRegion(
      child: Scaffold(
        body: WatchlistView(
          showBackButton: canPop,
          onExploreMovies: () => context.go(AppRoutes.home),
          onExploreTvShows: () => context.push(AppRoutes.tvShows),
        ),
      ),
    );
  }
}

class WatchlistView extends StatefulWidget {
  const WatchlistView({
    super.key,
    this.bottomContentPadding,
    this.onExploreMovies,
    this.onExploreTvShows,
    this.showBackButton = false,
  });

  final double? bottomContentPadding;
  final VoidCallback? onExploreMovies;
  final VoidCallback? onExploreTvShows;
  final bool showBackButton;

  @override
  State<WatchlistView> createState() => _WatchlistViewState();
}

class _WatchlistViewState extends State<WatchlistView> {
  final ScrollController _scrollController = ScrollController();
  Locale? _contentLocale;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = _maybeReadCubit(context);
      if (cubit != null) {
        unawaited(cubit.loadTab(cubit.state.selectedMediaType));
      }
    });
  }

  WatchlistCubit? _maybeReadCubit(BuildContext context) {
    try {
      return context.read<WatchlistCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_contentLocale != null && _contentLocale != locale) {
      final cubit = _maybeReadCubit(context);
      if (cubit != null) {
        unawaited(cubit.syncAll(forceRefresh: true));
      }
    }
    _contentLocale = locale;
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >=
        position.maxScrollExtent -
            AppConstants.watchlistPaginationScrollThreshold) {
      final cubit = context.read<WatchlistCubit>();
      unawaited(cubit.loadNextPage(cubit.state.selectedMediaType));
    }
  }

  void _resetScrollPosition() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _openItemDetails(WatchlistMedia item) async {
    if (item.id <= 0) return;
    final path = switch (item.mediaType) {
      MediaType.movie => AppRoutes.movieDetailsPath(item.id),
      MediaType.tv => AppRoutes.tvShowDetailsPath(item.id),
    };
    await context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _maybeReadCubit(context);
    if (cubit == null) return const SizedBox.shrink();
    final locale = AppLocalizations.of(context)!;

    return MultiBlocListener(
      listeners: [
        BlocListener<WatchlistCubit, WatchlistState>(
          listenWhen: (previous, current) =>
              previous.scrollResetNonce != current.scrollResetNonce,
          listener: (_, _) => _resetScrollPosition(),
        ),
        BlocListener<WatchlistCubit, WatchlistState>(
          listenWhen: (previous, current) =>
              previous.paginationErrorNonce != current.paginationErrorNonce &&
              current.paginationErrorMessage != null,
          listener: (context, state) {
            final message = state.paginationErrorMessage;
            if (message != null) {
              context.showSnack(localizeMessage(message, locale));
            }
          },
        ),
      ],
      child: Column(
        children: [
          Entrance(
            offset: const Offset(0, -0.15),
            child: BlocBuilder<WatchlistCubit, WatchlistState>(
              buildWhen: (previous, current) =>
                  previous.selectedMediaType != current.selectedMediaType,
              builder: (context, state) => WatchlistHeader(
                selectedMediaType: state.selectedMediaType,
                showBackButton: widget.showBackButton,
                onMediaTypeSelected: (mediaType) =>
                    unawaited(cubit.selectMediaType(mediaType)),
              ),
            ),
          ),
          Entrance(
            delay: AppConstants.entranceStep,
            offset: const Offset(0, 0.12),
            child: BlocBuilder<WatchlistCubit, WatchlistState>(
              buildWhen: (previous, current) =>
                  previous.selectedMediaType != current.selectedMediaType ||
                  previous.activeStatus != current.activeStatus ||
                  previous.activeCount != current.activeCount,
              builder: (context, state) {
                final isLoading =
                    state.activeStatus == WatchlistStatus.initial ||
                    state.activeStatus == WatchlistStatus.loading;
                final count = state.activeCount;
                final onExplore = switch (state.selectedMediaType) {
                  MediaType.movie => widget.onExploreMovies,
                  MediaType.tv => widget.onExploreTvShows,
                };
                return MediaCollectionCountHeader(
                  isLoading: isLoading,
                  isHidden:
                      state.activeStatus == WatchlistStatus.failure ||
                      (!isLoading && count == 0),
                  label: locale.watchlistCountToWatch(
                    count,
                    locale.integer(count),
                  ),
                  trailingLabel: onExplore != null ? locale.discoverMore : null,
                  onTrailingTap: onExplore,
                );
              },
            ),
          ),
          Expanded(
            child: Entrance(
              delay: AppConstants.entranceStep * 2,
              offset: const Offset(0, 0.12),
              child: BlocBuilder<WatchlistCubit, WatchlistState>(
                buildWhen: (previous, current) =>
                    previous.selectedMediaType != current.selectedMediaType ||
                    previous.activeStatus != current.activeStatus ||
                    previous.visibleItems != current.visibleItems ||
                    previous.activeIsLoadingMore !=
                        current.activeIsLoadingMore ||
                    previous.activeErrorMessage != current.activeErrorMessage,
                builder: (context, state) =>
                    _buildListBody(context, state, cubit),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    WatchlistState state,
    WatchlistCubit cubit,
  ) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;
    final bottomPadding = widget.bottomContentPadding ?? dimens.dim24;

    if (state.activeStatus == WatchlistStatus.initial ||
        state.activeStatus == WatchlistStatus.loading) {
      return AppContentConstraint(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            0,
            dimens.dim24,
            bottomPadding,
          ),
          itemCount: AppConstants.watchlistShimmerCount,
          separatorBuilder: (_, _) => SizedBox(height: dimens.dim12),
          itemBuilder: (_, _) => const MediaListCardShimmer(),
        ),
      );
    }

    if (state.activeStatus == WatchlistStatus.failure) {
      return AppErrorView(
        errorMessage: state.activeErrorMessage,
        defaultErrorMessage: locale.failedToLoadWatchlist,
        onRetry: () => unawaited(cubit.refreshActiveTab()),
      );
    }

    final items = state.visibleItems;
    if (items.isEmpty) {
      final onExplore = switch (state.selectedMediaType) {
        MediaType.movie => widget.onExploreMovies,
        MediaType.tv => widget.onExploreTvShows,
      };
      return WatchlistEmptyView(
        mediaType: state.selectedMediaType,
        onExploreTap: onExplore,
      );
    }

    final itemCount = items.length + (state.activeIsLoadingMore ? 1 : 0);

    return AppContentConstraint(
      child: RefreshIndicator(
        onRefresh: () => cubit.refreshActiveTab(),
        child: ListView.separated(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            0,
            dimens.dim24,
            bottomPadding,
          ),
          itemCount: itemCount,
          separatorBuilder: (_, _) => SizedBox(height: dimens.dim12),
          itemBuilder: (context, index) {
            if (index >= items.length) {
              return const MediaListCardShimmer();
            }
            final item = items[index];
            final displayTitle = item.title.isNotEmpty
                ? item.title
                : locale.notAvailable;
            return MediaListCard(
              key: ValueKey<String>(
                'watchlist_${item.mediaType.name}_${item.id}',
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
              onTap: () => _openItemDetails(item),
              favoriteBadgeBuilder: (_) => WatchlistToggleBadge(
                mediaType: item.mediaType,
                mediaId: item.id,
                item: item,
                title: displayTitle,
                size: dimens.dim28,
                iconSize: dimens.dim15,
                switchDuration: AppConstants.iconSwitchDuration,
                usePressScale: true,
              ),
            );
          },
        ),
      ),
    );
  }
}
