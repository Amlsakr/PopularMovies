import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';

/// Shared count/section row shown above media list and grid screens.
class MediaCollectionCountHeader extends StatelessWidget {
  const MediaCollectionCountHeader({
    super.key,
    required this.isLoading,
    required this.label,
    this.labelKey,
    this.isHidden = false,
    this.trailingLabel,
    this.onTrailingTap,
    this.trailingWidget,
    this.trailingShimmer,
    this.loadingWidget,
    this.letterSpacing,
    this.padding,
  });

  final bool isLoading;
  final bool isHidden;
  final String label;
  final Key? labelKey;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;
  final Widget? trailingWidget;
  final Widget? trailingShimmer;
  final Widget? loadingWidget;
  final double? letterSpacing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;
    final typography = context.typography;

    if (isHidden) {
      return const SizedBox.shrink();
    }

    final Widget leadingChild = isLoading
        ? (loadingWidget ??
              AppShimmer(
                child: ShimmerBox(
                  width: dimens.dim80,
                  height: dimens.dim18,
                  radius: dimens.dim6,
                ),
              ))
        : Text(
            label,
            key: labelKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: typography.largeSemiBold.copyWith(
              color: colors.mirageApprox,
              letterSpacing: letterSpacing != null
                  ? context.letterSpacing(letterSpacing!)
                  : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );

    final Widget? resolvedTrailing = isLoading
        ? trailingShimmer
        : (trailingWidget ??
              (trailingLabel != null && onTrailingTap != null
                  ? InkWell(
                      onTap: onTrailingTap,
                      borderRadius: BorderRadius.circular(dimens.dim8),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: dimens.dim4,
                          vertical: dimens.dim2,
                        ),
                        child: Text(
                          trailingLabel!,
                          style: typography.xSmallSemiBold.copyWith(
                            color: colors.governorBayApprox,
                          ),
                        ),
                      ),
                    )
                  : null));

    return AppContentConstraint(
      child: Padding(
        padding:
            padding ??
            EdgeInsetsDirectional.fromSTEB(
              dimens.dim24,
              dimens.dim24,
              dimens.dim24,
              dimens.dim16,
            ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(child: leadingChild),
            if (resolvedTrailing != null) resolvedTrailing,
          ],
        ),
      ),
    );
  }
}
