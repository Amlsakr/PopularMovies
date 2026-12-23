import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class Entrance extends StatelessWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.25),
  });
  final Widget child;
  final Duration delay;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return child
        .animate(delay: delay)
        .fadeIn(duration: AppConstants.entranceDuration, curve: Curves.easeOut)
        .slide(
          begin: offset,
          end: Offset.zero,
          duration: AppConstants.entranceDuration,
          curve: Curves.easeOutBack,
        );
  }
}
