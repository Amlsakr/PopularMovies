import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class MovieDetailsErrorView extends StatefulWidget {
  const MovieDetailsErrorView({super.key, this.onRetry, this.errorMessage});

  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  State<MovieDetailsErrorView> createState() => _MovieDetailsErrorViewState();
}

class _MovieDetailsErrorViewState extends State<MovieDetailsErrorView> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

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
              widget.errorMessage ?? AppString.failedToLoadMovieDetails,
              textAlign: TextAlign.center,
              style: typography.smallRegular.copyWith(color: colors.outline),
            ),
            if (widget.onRetry != null) ...[
              SizedBox(height: dimens.dim20),
              Listener(
                onPointerDown: (_) => setState(() => _pressed = true),
                onPointerUp: (_) => setState(() => _pressed = false),
                onPointerCancel: (_) => setState(() => _pressed = false),
                child: AnimatedScale(
                  scale: _pressed ? 0.97 : 1,
                  duration: reduceMotion
                      ? Duration.zero
                      : AppConstants.pressScaleDuration,
                  curve: Curves.easeOut,
                  child: FilledButton(
                    onPressed: widget.onRetry,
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
              ),
            ],
          ],
        ),
      ),
    );
  }
}
