import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

/// Centers [child] and constrains its width to `dimens.maxContentWidth` minus
/// twice [horizontalInset].
class MediaDetailsContentConstraint extends StatelessWidget {
  const MediaDetailsContentConstraint({
    super.key,
    required this.child,
    this.horizontalInset = 0,
  });

  final Widget child;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final maxWidth = (dimens.maxContentWidth - (horizontalInset * 2)).clamp(
      0.0,
      double.infinity,
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
