import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

class MediaPosterImage extends StatelessWidget {
  const MediaPosterImage({
    super.key,
    required this.imageUrl,
    required this.fallbackBuilder,
    required this.placeholderBuilder,
  });

  final String? imageUrl;
  final WidgetBuilder fallbackBuilder;
  final WidgetBuilder placeholderBuilder;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return fallbackBuilder(context);
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, _) => placeholderBuilder(context),
      errorWidget: (context, _, _) => fallbackBuilder(context),
    );
  }
}

class MediaGradientFallback extends StatelessWidget {
  const MediaGradientFallback({super.key, this.gradientColors, this.child});

  final List<Color>? gradientColors;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors:
              gradientColors ?? [colors.chambrayApprox, colors.scrimOverlay],
        ),
      ),
      child: child,
    );
  }
}
