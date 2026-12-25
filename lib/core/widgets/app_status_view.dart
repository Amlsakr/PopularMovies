import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

class AppStatusView extends StatelessWidget {
  const AppStatusView({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.message,
    this.title,
    this.messageHeight,
    this.actionLabel,
    this.onAction,
    this.actionHorizontalPadding,
    this.actionVerticalPadding,
    this.scrollable = false,
  });

  final IconData icon;
  final Color iconColor;
  final String? title;
  final String message;
  final double? messageHeight;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double? actionHorizontalPadding;
  final double? actionVerticalPadding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dimens.dim64,
          height: dimens.dim64,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: dimens.dim32, color: iconColor),
        ),
        SizedBox(height: dimens.dim16),
        if (title != null) ...[
          Text(
            title!,
            textAlign: TextAlign.center,
            style: typography.mediumSemiBold.copyWith(
              color: colors.mirageApprox,
            ),
          ),
          SizedBox(height: dimens.dim8),
        ],
        Text(
          message,
          textAlign: TextAlign.center,
          style: typography.smallRegular.copyWith(
            color: colors.mutedText,
            height: messageHeight,
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          SizedBox(height: dimens.dim20),
          PressScale(
            child: FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: colors.governorBayApprox,
                foregroundColor: colorScheme.onSecondary,
                padding: EdgeInsets.symmetric(
                  horizontal: actionHorizontalPadding ?? dimens.dim28,
                  vertical: actionVerticalPadding ?? dimens.dim12,
                ),
                shape: const StadiumBorder(),
              ),
              child: Text(
                actionLabel!,
                style: typography.smallSemiBold.copyWith(
                  color: colorScheme.onSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    if (scrollable) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: dimens.dim32,
            vertical: dimens.dim24,
          ),
          child: content,
        ),
      );
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: dimens.dim32),
        child: content,
      ),
    );
  }
}
