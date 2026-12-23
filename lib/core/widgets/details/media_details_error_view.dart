import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

class MediaDetailsErrorView extends StatelessWidget {
  const MediaDetailsErrorView({
    super.key,
    required this.defaultErrorMessage,
    this.onRetry,
    this.errorMessage,
  });

  final String? errorMessage;
  final String defaultErrorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: dimens.dim32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: dimens.dim64,
              height: dimens.dim64,
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: dimens.dim32,
                color: colors.crimsonApprox,
              ),
            ),
            SizedBox(height: dimens.dim16),
            Text(
              nonEmptyOrNull(errorMessage) ?? defaultErrorMessage,
              textAlign: TextAlign.center,
              style: typography.smallRegular.copyWith(color: colors.mutedText),
            ),
            if (onRetry != null) ...[
              SizedBox(height: dimens.dim20),
              PressScale(
                child: FilledButton(
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.governorBayApprox,
                    foregroundColor: colorScheme.onSecondary,
                    padding: EdgeInsets.symmetric(
                      horizontal: dimens.dim28,
                      vertical: dimens.dim12,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    AppString.retry,
                    style: typography.smallSemiBold.copyWith(
                      color: colorScheme.onSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
