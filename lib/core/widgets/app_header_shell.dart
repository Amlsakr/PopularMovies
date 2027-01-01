import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';

/// Shared rounded top header shell used by browse, search, and collection views.
class AppHeaderShell extends StatelessWidget {
  const AppHeaderShell({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.bottomRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? bottomRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.porcelainApprox,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(bottomRadius ?? dimens.dim22),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: AppContentConstraint(
          child: Padding(
            padding:
                padding ??
                EdgeInsetsDirectional.fromSTEB(
                  dimens.dim24,
                  dimens.dim24,
                  dimens.dim24,
                  dimens.dim16,
                ),
            child: child,
          ),
        ),
      ),
    );
  }
}
