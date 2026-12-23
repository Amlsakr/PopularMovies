import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import 'media_details_content_constraint.dart';
import 'media_details_hero_layout.dart';

class MediaDetailsShimmer extends StatelessWidget {
  const MediaDetailsShimmer({
    super.key,
    this.includeSeasonsPlaceholder = false,
    this.includeSecondaryActionPlaceholder = false,
  });

  final bool includeSeasonsPlaceholder;
  final bool includeSecondaryActionPlaceholder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final mediaPadding = MediaQuery.paddingOf(context);
    final posterHeight = dimens.dim160;

    Widget block({
      double? width,
      required double height,
      double? radius,
      Color? color,
    }) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color ?? colors.surfaceContainer,
          borderRadius: BorderRadius.circular(radius ?? dimens.dim12),
        ),
      );
    }

    final skeleton = SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: mediaPadding.bottom + dimens.dim28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MediaDetailsHeroLayout(
            backdrop: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: AppConstants.shimmerBackdropGradientStops,
                  colors: [
                    colors.surfaceContainer,
                    colors.surfaceContainer,
                    scaffoldColor,
                  ],
                ),
              ),
            ),
            poster: Container(
              width: dimens.dim112,
              height: posterHeight,
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(dimens.dim15),
                border: Border.all(color: scaffoldColor, width: dimens.dim4),
              ),
            ),
            info: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: dimens.dim8,
                  runSpacing: dimens.dim6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    block(
                      width: dimens.dim55,
                      height: dimens.dim24,
                      radius: dimens.dim32,
                    ),
                    block(
                      width: dimens.dim80,
                      height: dimens.dim14,
                      radius: dimens.dim6,
                    ),
                  ],
                ),
                SizedBox(height: dimens.dim8),
                block(
                  width: double.infinity,
                  height: dimens.dim24,
                  radius: dimens.dim8,
                ),
                SizedBox(height: dimens.dim6),
                block(
                  width: dimens.dim125,
                  height: dimens.dim14,
                  radius: dimens.dim6,
                ),
              ],
            ),
          ),
          MediaDetailsContentConstraint(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                dimens.dim24,
                dimens.dim16,
                dimens.dim24,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: dimens.dim8,
                    runSpacing: dimens.dim8,
                    children: [
                      block(
                        width: dimens.dim80,
                        height: dimens.dim32,
                        radius: dimens.dim8,
                      ),
                      block(
                        width: dimens.dim70,
                        height: dimens.dim32,
                        radius: dimens.dim8,
                      ),
                      block(
                        width: dimens.dim92,
                        height: dimens.dim32,
                        radius: dimens.dim8,
                      ),
                    ],
                  ),
                  SizedBox(height: dimens.dim16),
                  block(
                    width: double.infinity,
                    height: dimens.dim74,
                    radius: dimens.dim18,
                  ),
                  SizedBox(height: dimens.dim16),
                  block(
                    width: double.infinity,
                    height: dimens.dim134,
                    radius: dimens.dim18,
                  ),
                  if (includeSeasonsPlaceholder) ...[
                    SizedBox(height: dimens.dim16),
                    block(
                      width: double.infinity,
                      height: dimens.dim200,
                      radius: dimens.dim18,
                    ),
                  ],
                  SizedBox(height: dimens.dim16),
                  block(
                    width: double.infinity,
                    height: dimens.dim92,
                    radius: dimens.dim18,
                  ),
                  SizedBox(height: dimens.dim20),
                  Row(
                    children: [
                      Expanded(
                        flex: AppConstants.primaryActionFlex,
                        child: block(height: dimens.dim48, radius: dimens.dim32),
                      ),
                      if (includeSecondaryActionPlaceholder) ...[
                        SizedBox(width: dimens.dim12),
                        Expanded(
                          flex: AppConstants.secondaryActionFlex,
                          child: block(
                            height: dimens.dim48,
                            radius: dimens.dim32,
                          ),
                        ),
                      ],
                      SizedBox(width: dimens.dim12),
                      Expanded(
                        flex: AppConstants.secondaryActionFlex,
                        child: block(height: dimens.dim48, radius: dimens.dim32),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (MediaQuery.disableAnimationsOf(context)) return skeleton;

    return skeleton
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          duration: AppConstants.shimmerDuration,
          color: colors.outlineVariant.withValues(
            alpha: AppConstants.shimmerHighlightOpacity,
          ),
        );
  }
}
