import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Builds a transparent status bar [SystemUiOverlayStyle] for light or dark icons.
SystemUiOverlayStyle adaptiveStatusBarStyle({required bool useLightIcons}) =>
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: useLightIcons ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: useLightIcons
          ? Brightness.light
          : Brightness.dark,
    );

/// Wraps [child] in an [AnnotatedRegion] configured with a transparent status
/// bar whose icon brightness adapts to the active theme (or [useLightIcons]).
class AppAnnotatedRegion extends StatelessWidget {
  const AppAnnotatedRegion({
    super.key,
    required this.child,
    this.useLightIcons,
  });

  final Widget child;
  final bool? useLightIcons;

  @override
  Widget build(BuildContext context) {
    final isLightIcons =
        useLightIcons ?? Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: adaptiveStatusBarStyle(useLightIcons: isLightIcons),
      child: child,
    );
  }
}
