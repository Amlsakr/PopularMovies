import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

class AuthButton extends StatefulWidget {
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

  @override
  State<AuthButton> createState() => _AuthButtonState();
}

class _AuthButtonState extends State<AuthButton> {
  bool _pressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return Listener(
      onPointerDown: _isEnabled ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: _isEnabled ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel: _isEnabled
          ? (_) => setState(() => _pressed = false)
          : null,
      child: AnimatedScale(
        scale: (_pressed && _isEnabled) ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: SizedBox(
          width: double.infinity,
          height: dimens.dim55,
          child: FilledButton(
            onPressed: _isEnabled ? widget.onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: widget.background,
              foregroundColor: widget.foreground,
              disabledBackgroundColor: widget.background.withValues(
                alpha: 0.65,
              ),
              disabledForegroundColor: widget.foreground.withValues(alpha: 0.8),
              shape: const StadiumBorder(),
              textStyle: context.typography.mediumSemiBold,
            ),
            child: widget.isLoading
                ? SizedBox(
                    width: dimens.dim20,
                    height: dimens.dim20,
                    child: CircularProgressIndicator(
                      strokeWidth: dimens.dim2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.foreground,
                      ),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: dimens.dim22),
                        SizedBox(width: dimens.dim8),
                      ],
                      Text(widget.label),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
