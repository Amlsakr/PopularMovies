import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class MovieDetailsShimmer extends StatelessWidget {
  const MovieDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final mediaPadding = MediaQuery.paddingOf(context);
    final topInset = mediaPadding.top;
    final backdropHeight = dimens.dim260 + topInset;
    final posterHeight = dimens.dim160;
    final overlap = dimens.dim64;
    final minTextAreaHeight = posterHeight - overlap;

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
          Stack(
            children: [
              Container(
                height: backdropHeight,
                width: double.infinity,
                color: colors.surfaceContainer,
              ),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: dimens.maxContentWidth),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: backdropHeight - overlap,
                      left: dimens.dim24,
                      right: dimens.dim24,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: dimens.dim112,
                          height: posterHeight,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainer,
                            borderRadius: BorderRadius.circular(dimens.dim15),
                            border: Border.all(
                              color: scaffoldColor,
                              width: dimens.dim4,
                            ),
                          ),
                        ),
                        SizedBox(width: dimens.dim16),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: overlap),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: minTextAreaHeight,
                              ),
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: dimens.dim4),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          block(
                                            width: dimens.dim55,
                                            height: dimens.dim24,
                                            radius: dimens.dim32,
                                          ),
                                          SizedBox(width: dimens.dim8),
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
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: dimens.maxContentWidth),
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
                    Row(
                      children: [
                        block(
                          width: dimens.dim80,
                          height: dimens.dim32,
                          radius: dimens.dim8,
                        ),
                        SizedBox(width: dimens.dim8),
                        block(
                          width: dimens.dim70,
                          height: dimens.dim32,
                          radius: dimens.dim8,
                        ),
                        SizedBox(width: dimens.dim8),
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
                          flex: 4,
                          child: block(
                            height: dimens.dim48,
                            radius: dimens.dim32,
                          ),
                        ),
                        SizedBox(width: dimens.dim12),
                        Expanded(
                          flex: 1,
                          child: block(
                            height: dimens.dim48,
                            radius: dimens.dim32,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
          color: colors.outlineVariant.withValues(alpha: 0.45),
        );
  }
}
