import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/details/media_details_actions_bar.dart';

import '../bloc/tv_show_details_bloc.dart';
import '../bloc/tv_show_details_event.dart';
import '../bloc/tv_show_details_state.dart';

class TvShowDetailsActionsSection extends StatelessWidget {
  const TvShowDetailsActionsSection({
    super.key,
    required this.tvId,
    required this.title,
    this.homepage,
  });

  final int tvId;
  final String title;
  final String? homepage;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TvShowDetailsBloc, TvShowDetailsState, bool>(
      selector: (state) => state.isInWatchlist,
      builder: (context, isInWatchlist) {
        return MediaDetailsActionsBar(
          mediaId: tvId,
          title: title,
          fallbackTitle: AppString.tvShowDetailsTitle,
          homepage: homepage,
          fallbackWebPrefix: AppString.tmdbTvWebPrefix,
          primaryLabel: isInWatchlist
              ? AppString.inWatchlist
              : AppString.addToWatchlist,
          primaryIcon: isInWatchlist
              ? Icons.bookmark_added_rounded
              : Icons.bookmark_add_outlined,
          primaryToggled: isInWatchlist,
          onPrimaryPressed: () => context.read<TvShowDetailsBloc>().add(
            const TvShowDetailsWatchlistToggled(),
          ),
          showSecondaryHomepageButton: true,
          shareTooltip: AppString.shareTvShow,
          copiedMessage: AppString.tvLinkCopiedToClipboard,
        );
      },
    );
  }
}
