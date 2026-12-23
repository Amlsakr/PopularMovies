import 'package:flutter/material.dart';

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color shirazApprox;
  final Color porcelainApprox;
  final Color governorBayApprox;
  final Color chambrayApprox;
  final Color mirageApprox;
  final Color mysticApprox;
  final Color rhinoApprox;
  final Color doveGrayApprox;
  final Color crimsonApprox;
  final Color glassOverlay;
  final Color cardShadow;
  final Color navBarShadow;
  final Color navBarInactive;
  final Color outline;
  final Color outlineVariant;
  final Color surfaceContainer;
  final Color scrimOverlay;
  final Color badgeScrim;
  final Color ironApprox;
  final Color dustyGrayApprox;
  final Color mutedText;
  final Color scrimForeground;

  const AppColorsExtension({
    required this.shirazApprox,
    required this.porcelainApprox,
    required this.governorBayApprox,
    required this.chambrayApprox,
    required this.mirageApprox,
    required this.mysticApprox,
    required this.rhinoApprox,
    required this.doveGrayApprox,
    required this.crimsonApprox,
    required this.glassOverlay,
    required this.cardShadow,
    required this.navBarShadow,
    required this.navBarInactive,
    required this.outline,
    required this.outlineVariant,
    required this.surfaceContainer,
    required this.scrimOverlay,
    required this.badgeScrim,
    required this.ironApprox,
    required this.dustyGrayApprox,
    required this.mutedText,
    required this.scrimForeground,
  });

  @override
  AppColorsExtension copyWith({
    Color? shirazApprox,
    Color? porcelainApprox,
    Color? governorBayApprox,
    Color? chambrayApprox,
    Color? mirageApprox,
    Color? mysticApprox,
    Color? rhinoApprox,
    Color? doveGrayApprox,
    Color? crimsonApprox,
    Color? glassOverlay,
    Color? cardShadow,
    Color? navBarShadow,
    Color? navBarInactive,
    Color? outline,
    Color? outlineVariant,
    Color? surfaceContainer,
    Color? scrimOverlay,
    Color? badgeScrim,
    Color? ironApprox,
    Color? dustyGrayApprox,
    Color? mutedText,
    Color? scrimForeground,
  }) {
    return AppColorsExtension(
      shirazApprox: shirazApprox ?? this.shirazApprox,
      porcelainApprox: porcelainApprox ?? this.porcelainApprox,
      governorBayApprox: governorBayApprox ?? this.governorBayApprox,
      chambrayApprox: chambrayApprox ?? this.chambrayApprox,
      mirageApprox: mirageApprox ?? this.mirageApprox,
      mysticApprox: mysticApprox ?? this.mysticApprox,
      rhinoApprox: rhinoApprox ?? this.rhinoApprox,
      doveGrayApprox: doveGrayApprox ?? this.doveGrayApprox,
      crimsonApprox: crimsonApprox ?? this.crimsonApprox,
      glassOverlay: glassOverlay ?? this.glassOverlay,
      cardShadow: cardShadow ?? this.cardShadow,
      navBarShadow: navBarShadow ?? this.navBarShadow,
      navBarInactive: navBarInactive ?? this.navBarInactive,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      scrimOverlay: scrimOverlay ?? this.scrimOverlay,
      badgeScrim: badgeScrim ?? this.badgeScrim,
      ironApprox: ironApprox ?? this.ironApprox,
      dustyGrayApprox: dustyGrayApprox ?? this.dustyGrayApprox,
      mutedText: mutedText ?? this.mutedText,
      scrimForeground: scrimForeground ?? this.scrimForeground,
    );
  }

  @override
  AppColorsExtension lerp(covariant AppColorsExtension? other, double t) {
    if (other == null) return this;
    return AppColorsExtension(
      shirazApprox: Color.lerp(shirazApprox, other.shirazApprox, t)!,
      porcelainApprox: Color.lerp(porcelainApprox, other.porcelainApprox, t)!,
      governorBayApprox: Color.lerp(
        governorBayApprox,
        other.governorBayApprox,
        t,
      )!,
      chambrayApprox: Color.lerp(chambrayApprox, other.chambrayApprox, t)!,
      mirageApprox: Color.lerp(mirageApprox, other.mirageApprox, t)!,
      mysticApprox: Color.lerp(mysticApprox, other.mysticApprox, t)!,
      rhinoApprox: Color.lerp(rhinoApprox, other.rhinoApprox, t)!,
      doveGrayApprox: Color.lerp(doveGrayApprox, other.doveGrayApprox, t)!,
      crimsonApprox: Color.lerp(crimsonApprox, other.crimsonApprox, t)!,
      glassOverlay: Color.lerp(glassOverlay, other.glassOverlay, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      navBarShadow: Color.lerp(navBarShadow, other.navBarShadow, t)!,
      navBarInactive: Color.lerp(navBarInactive, other.navBarInactive, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      scrimOverlay: Color.lerp(scrimOverlay, other.scrimOverlay, t)!,
      badgeScrim: Color.lerp(badgeScrim, other.badgeScrim, t)!,
      ironApprox: Color.lerp(ironApprox, other.ironApprox, t)!,
      dustyGrayApprox: Color.lerp(dustyGrayApprox, other.dustyGrayApprox, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      scrimForeground: Color.lerp(scrimForeground, other.scrimForeground, t)!,
    );
  }
}
