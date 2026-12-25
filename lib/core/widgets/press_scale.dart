import 'package:flutter/material.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

/// Scales [child] down while pressed, respecting `MediaQuery.disableAnimationsOf`.
///
/// Isolates pointer-press state so tapping one button does not rebuild sibling
/// widgets.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scale = AppConstants.buttonPressScale,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isActive = widget.enabled && _pressed;

    return Listener(
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: widget.enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: widget.enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: isActive ? widget.scale : 1,
        duration: reduceMotion
            ? Duration.zero
            : AppConstants.pressScaleDuration,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
