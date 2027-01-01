import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/presentation/details/media_details_state.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';

import 'package:popular_movies/core/widgets/app_error_view.dart';
import 'media_details_scaffold.dart';
import 'media_details_shimmer.dart';
import 'staggered_sections.dart';

/// Shared details screen shell handling loading shimmer, error/retry view,
/// pull-to-refresh, refresh-error snackbars, floating back/favorite header,
/// and staggered body sections.
class MediaDetailsView<
  B extends StateStreamable<S>,
  T,
  S extends MediaDetailsState<T, S>
>
    extends StatelessWidget {
  const MediaDetailsView({
    super.key,
    required this.backTooltip,
    required this.defaultErrorMessage,
    this.includeSeasonsPlaceholder = false,
    this.includeSecondaryActionPlaceholder = false,
    required this.onRefresh,
    required this.onFavoriteToggled,
    required this.heroBuilder,
    required this.sectionsBuilder,
  });

  final String backTooltip;
  final String defaultErrorMessage;
  final bool includeSeasonsPlaceholder;
  final bool includeSecondaryActionPlaceholder;
  final VoidCallback onRefresh;
  final VoidCallback onFavoriteToggled;
  final Widget Function(BuildContext context, T details) heroBuilder;
  final List<DetailsSection> Function(BuildContext context, T details)
  sectionsBuilder;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloc = context.read<B>();

    final bodyWidget = BlocBuilder<B, S>(
      buildWhen: (previous, current) {
        if (previous.details != null && current.details != null) {
          return previous.details != current.details;
        }
        if (previous.details == null && current.details == null) {
          if (previous.isInitialLoading && current.isInitialLoading) {
            return false;
          }
          return previous.isInitialLoading != current.isInitialLoading ||
              previous.errorMessage != current.errorMessage ||
              previous.canRetry != current.canRetry;
        }
        return true;
      },
      builder: (context, state) {
        final details = state.details;

        if (details == null) {
          if (state.isInitialLoading) {
            return MediaDetailsShimmer(
              includeSeasonsPlaceholder: includeSeasonsPlaceholder,
              includeSecondaryActionPlaceholder:
                  includeSecondaryActionPlaceholder,
            );
          }
          return AppErrorView(
            errorMessage: state.errorMessage,
            defaultErrorMessage: defaultErrorMessage,
            onRetry: state.canRetry ? onRefresh : null,
          );
        }

        final mediaPadding = MediaQuery.paddingOf(context);

        return RefreshIndicator(
          edgeOffset: mediaPadding.top,
          displacement: dimens.dim55,
          onRefresh: () {
            if (!bloc.state.canRetry || bloc.state.isRefreshing) {
              return Future<void>.value();
            }
            return waitForDetailsRefresh<S>(
              bloc,
              isInProgress: (next) =>
                  next.isRefreshing ||
                  next.status == MediaDetailsLoadStatus.loading,
              isDone: (next) =>
                  !next.isRefreshing &&
                  next.status != MediaDetailsLoadStatus.loading,
              trigger: onRefresh,
            );
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: mediaPadding.bottom + dimens.dim28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heroBuilder(context, details),
                StaggeredSections(sections: sectionsBuilder(context, details)),
              ],
            ),
          ),
        );
      },
    );

    return BlocListener<B, S>(
      listenWhen: (previous, current) =>
          previous.refreshErrorNonce != current.refreshErrorNonce &&
          current.refreshErrorMessage != null,
      listener: (context, state) {
        final message = state.refreshErrorMessage;
        if (message != null) {
          context.showSnack(
            localizeMessage(message, AppLocalizations.of(context)!),
          );
        }
      },
      child: MediaDetailsScaffold(
        backTooltip: backTooltip,
        onBack: () => handleDetailsBack(context),
        favoriteButton: BlocSelector<B, S, ({bool canRetry, bool isFavorite})>(
          selector: (state) =>
              (canRetry: state.canRetry, isFavorite: state.isFavorite),
          builder: (context, favState) {
            if (!favState.canRetry) {
              return const SizedBox.shrink();
            }
            return DetailsFavoriteToggleButton(
              isFavorite: favState.isFavorite,
              onTap: onFavoriteToggled,
            );
          },
        ),
        body: BlocSelector<B, S, bool>(
          selector: (state) => state.details != null || isDark,
          builder: (context, useLightStatusIcons) {
            return AppAnnotatedRegion(
              useLightIcons: useLightStatusIcons,
              child: bodyWidget,
            );
          },
        ),
      ),
    );
  }
}
