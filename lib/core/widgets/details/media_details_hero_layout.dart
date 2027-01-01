import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

import 'package:popular_movies/core/widgets/app_content_constraint.dart';

/// Shared hero geometry shell reused by [MediaDetailsHeroHeader] and
/// [MediaDetailsShimmer] so loading skeletons stay aligned with loaded content.
class MediaDetailsHeroLayout extends StatelessWidget {
  const MediaDetailsHeroLayout({
    super.key,
    required this.backdrop,
    required this.poster,
    required this.info,
  });

  final Widget backdrop;
  final Widget poster;
  final Widget info;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final topInset = MediaQuery.paddingOf(context).top;
    final backdropHeight = dimens.dim260 + topInset;
    final posterHeight = dimens.dim160;
    final overlap = dimens.dim64;
    final minTextAreaHeight = posterHeight - overlap;

    return Stack(
      children: [
        SizedBox(
          height: backdropHeight,
          width: double.infinity,
          child: backdrop,
        ),
        AppContentConstraint(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              top: backdropHeight - overlap,
              start: dimens.dim24,
              end: dimens.dim24,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                poster,
                SizedBox(width: dimens.dim16),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: overlap),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minTextAreaHeight),
                      child: Align(
                        alignment: AlignmentDirectional.bottomStart,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: dimens.dim4),
                          child: info,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
