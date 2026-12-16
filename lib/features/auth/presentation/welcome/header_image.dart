import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HeaderImage extends StatelessWidget {
  const HeaderImage({super.key, required this.height});
  final double height;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/images/login_bg.png',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          reduceMotion
              ? image
              : image.animate().scale(
                  begin: const Offset(1.12, 1.12),
                  end: const Offset(1, 1),
                  duration: 1400.ms,
                  curve: Curves.easeOutCubic,
                ),
          const ColoredBox(color: Color(0x33000000)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  backgroundColor.withValues(alpha: 0.4),
                  backgroundColor,
                ],
                stops: const [0.3, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
