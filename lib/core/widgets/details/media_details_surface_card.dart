import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_surface_card.dart';

class MediaDetailsSurfaceCard extends StatelessWidget {
  const MediaDetailsSurfaceCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      margin: EdgeInsets.symmetric(horizontal: context.dimens.dim24),
      padding: padding,
      child: child,
    );
  }
}
