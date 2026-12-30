import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final bool isLoading;

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return PressScale(
      enabled: _isEnabled,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: dimens.dim55),
        child: FilledButton(
          onPressed: _isEnabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: background.withValues(
              alpha: AppConstants.inactiveResetOpacity,
            ),
            disabledForegroundColor: foreground.withValues(
              alpha: AppConstants.authButtonDisabledOpacity,
            ),
            shape: const StadiumBorder(),
            textStyle: context.typography.mediumSemiBold,
          ),
          child: isLoading
              ? SizedBox(
                  width: dimens.dim20,
                  height: dimens.dim20,
                  child: CircularProgressIndicator(
                    strokeWidth: dimens.dim2,
                    valueColor: AlwaysStoppedAnimation<Color>(foreground),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: dimens.dim22),
                      SizedBox(width: dimens.dim8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
