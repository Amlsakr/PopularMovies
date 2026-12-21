import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/entrance.dart';

import 'bloc/movie_details_bloc.dart';
import 'bloc/movie_details_event.dart';
import 'bloc/movie_details_state.dart';
import 'widgets/movie_details_actions_section.dart';
import 'widgets/movie_details_attribution_section.dart';
import 'widgets/movie_details_error_view.dart';
import 'widgets/movie_details_genres_section.dart';
import 'widgets/movie_details_hero_header.dart';
import 'widgets/movie_details_overview_section.dart';
import 'widgets/movie_details_shimmer.dart';
import 'widgets/movie_details_stats_section.dart';

class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({super.key});

  static const Duration _step = AppConstants.entranceStep;

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final mediaPadding = MediaQuery.paddingOf(context);
    final bloc = context.read<MovieDetailsBloc>();

    return BlocListener<MovieDetailsBloc, MovieDetailsState>(
      listenWhen: (previous, current) =>
          previous.refreshErrorNonce != current.refreshErrorNonce &&
          current.refreshErrorMessage != null,
      listener: (context, state) {
        final message = state.refreshErrorMessage;
        if (message != null) {
          _showMessage(context, message);
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            BlocBuilder<MovieDetailsBloc, MovieDetailsState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.details != current.details ||
                  previous.errorMessage != current.errorMessage ||
                  previous.movieId != current.movieId,
              builder: (context, state) {
                final details = state.details;
                final useLightStatusIcons = details != null || isDark;

                Widget content;
                if (details == null) {
                  if (state.status == MovieDetailsLoadStatus.initial ||
                      state.status == MovieDetailsLoadStatus.loading) {
                    content = const MovieDetailsShimmer();
                  } else {
                    content = MovieDetailsErrorView(
                      errorMessage: state.errorMessage,
                      onRetry: state.movieId > 0
                          ? () => bloc.add(const MovieDetailsRefreshed())
                          : null,
                    );
                  }
                } else {
                  final hasAttribution =
                      (details.belongsToCollection?.name.trim().isNotEmpty ??
                          false) ||
                      details.productionCompanies.any(
                        (c) => c.name.trim().isNotEmpty,
                      );
                  var stepIndex = 0;
                  Duration nextDelay() => _step * (++stepIndex);

                  content = RefreshIndicator(
                    edgeOffset: mediaPadding.top,
                    displacement: dimens.dim55,
                    onRefresh: () async {
                      if (bloc.state.movieId <= 0 || bloc.state.isRefreshing) {
                        return;
                      }
                      final completed = bloc.stream
                          .cast<MovieDetailsState?>()
                          .firstWhere(
                            (next) =>
                                next != null &&
                                !next.isRefreshing &&
                                next.status != MovieDetailsLoadStatus.loading,
                            orElse: () => null,
                          );
                      bloc.add(const MovieDetailsRefreshed());
                      await completed;
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        bottom: mediaPadding.bottom + dimens.dim28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          MovieDetailsHeroHeader(details: details),
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: dimens.maxContentWidth,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (details.genres.isNotEmpty) ...[
                                    SizedBox(height: dimens.dim16),
                                    Entrance(
                                      delay: nextDelay(),
                                      offset: const Offset(0, 0.16),
                                      child: MovieDetailsGenresSection(
                                        genres: details.genres,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: dimens.dim16),
                                  Entrance(
                                    delay: nextDelay(),
                                    offset: const Offset(0, 0.16),
                                    child: MovieDetailsStatsSection(
                                      details: details,
                                    ),
                                  ),
                                  SizedBox(height: dimens.dim16),
                                  Entrance(
                                    delay: nextDelay(),
                                    offset: const Offset(0, 0.16),
                                    child: MovieDetailsOverviewSection(
                                      overview: details.overview,
                                    ),
                                  ),
                                  if (hasAttribution) ...[
                                    SizedBox(height: dimens.dim16),
                                    Entrance(
                                      delay: nextDelay(),
                                      offset: const Offset(0, 0.16),
                                      child: MovieDetailsAttributionSection(
                                        details: details,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: dimens.dim20),
                                  Entrance(
                                    delay: nextDelay(),
                                    offset: const Offset(0, 0.16),
                                    child: MovieDetailsActionsSection(
                                      details: details,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarBrightness: useLightStatusIcons
                        ? Brightness.dark
                        : Brightness.light,
                    statusBarIconBrightness: useLightStatusIcons
                        ? Brightness.light
                        : Brightness.dark,
                  ),
                  child: content,
                );
              },
            ),
            Positioned(
              top: mediaPadding.top + dimens.dim12,
              left: dimens.dim24,
              right: dimens.dim24,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: dimens.maxContentWidth - (dimens.dim24 * 2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ContextualHeaderButton(
                        tooltip: AppString.backToMovies,
                        onTap: () => _handleBack(context),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: dimens.dim20,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      BlocBuilder<MovieDetailsBloc, MovieDetailsState>(
                        buildWhen: (previous, current) =>
                            previous.isFavorite != current.isFavorite ||
                            previous.movieId != current.movieId,
                        builder: (context, state) {
                          if (state.movieId <= 0) {
                            return const SizedBox.shrink();
                          }
                          final reduceMotion = MediaQuery.disableAnimationsOf(
                            context,
                          );

                          return _ContextualHeaderButton(
                            tooltip: AppString.toggleFavorite,
                            toggled: state.isFavorite,
                            onTap: () =>
                                bloc.add(const MovieDetailsFavoriteToggled()),
                            child: AnimatedSwitcher(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : AppConstants.iconSwitchDuration,
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: Icon(
                                state.isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey<bool>(state.isFavorite),
                                size: dimens.dim20,
                                color: state.isFavorite
                                    ? colors.crimsonApprox
                                    : colorScheme.onPrimary,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContextualHeaderButton extends StatefulWidget {
  const _ContextualHeaderButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.toggled,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool? toggled;

  @override
  State<_ContextualHeaderButton> createState() =>
      _ContextualHeaderButtonState();
}

class _ContextualHeaderButtonState extends State<_ContextualHeaderButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      toggled: widget.toggled,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: Listener(
          onPointerDown: (_) => setState(() => _pressed = true),
          onPointerUp: (_) => setState(() => _pressed = false),
          onPointerCancel: (_) => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1,
            duration: reduceMotion
                ? Duration.zero
                : AppConstants.pressScaleDuration,
            curve: Curves.easeOut,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.glassOverlay,
                  width: dimens.dim1,
                ),
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: AppConstants.glassBlurSigma,
                    sigmaY: AppConstants.glassBlurSigma,
                  ),
                  child: Material(
                    color: colors.badgeScrim,
                    child: InkWell(
                      onTap: widget.onTap,
                      child: SizedBox(
                        width: dimens.dim40,
                        height: dimens.dim40,
                        child: Center(child: widget.child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
