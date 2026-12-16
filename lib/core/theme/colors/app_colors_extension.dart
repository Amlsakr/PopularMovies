import 'package:flutter/material.dart';

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color shirazApprox;
  final Color porcelainApprox;
  final Color governorBayApprox;
  final Color chambrayApprox;
  final Color mirageApprox;
  final Color mysticApprox;

  const AppColorsExtension({
    required this.shirazApprox,
    required this.porcelainApprox,
    required this.governorBayApprox,
    required this.chambrayApprox,
    required this.mirageApprox,
    required this.mysticApprox,
  });

  @override
  AppColorsExtension copyWith({
    Color? shirazApprox,
    Color? porcelainApprox,
    Color? governorBayApprox,
    Color? chambrayApprox,
    Color? mirageApprox,
    Color? mysticApprox,
  }) {
    return AppColorsExtension(
      shirazApprox: shirazApprox ?? this.shirazApprox,
      porcelainApprox: porcelainApprox ?? this.porcelainApprox,
      governorBayApprox: governorBayApprox ?? this.governorBayApprox,
      chambrayApprox: chambrayApprox ?? this.chambrayApprox,
      mirageApprox: mirageApprox ?? this.mirageApprox,
      mysticApprox: mysticApprox ?? this.mysticApprox,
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
    );
  }
}
