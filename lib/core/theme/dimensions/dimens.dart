import 'package:flutter/material.dart';

abstract final class Dimens {
  const Dimens();

  double get dim30;
  double get designWidth;
  double get designHeight;
  double get dim92;
  double get dim8;
  double get dim55;
  double get dim22;
  double get dim20;
  double get dim23;
  double get dim26;
  double get dim45;
  double get dim125;
  double get dim24;

  static const Dimens _mobile = DimensMobile();
  static const Dimens _tablet = DimensTablet();

  factory Dimens.of(BuildContext context) =>
      switch (MediaQuery.of(context).size.width) {
        < 600 => _mobile,
        _ => _tablet,
      };
}

final class DimensMobile extends Dimens {
  const DimensMobile();

  @override
  final double dim30 = 30;
  @override
  final double dim8 = 8;
  @override
  final double designWidth = 375;
  @override
  double get designHeight => 812;
  @override
  final double dim92 = 92;

  @override
  double get dim55 => 55;
  @override
  double get dim22 => 22;

  @override
  double get dim20 => 20;

  @override
  double get dim23 => 23;

  @override
  double get dim26 => 26;

  @override
  double get dim125 => 125;

  @override
  double get dim45 => 45;

  @override
  double get dim24 => 24;
}

final class DimensTablet extends Dimens {
  const DimensTablet();

  @override
  final double dim30 = 45;
  @override
  final double designWidth = 768;

  @override
  final double designHeight = 1024;
  @override
  final double dim92 = 92;

  @override
  double get dim8 => 8;

  @override
  double get dim55 => 83;

  @override
  double get dim22 => 33;

  @override
  double get dim20 => 30;

  @override
  double get dim23 => 34;

  @override
  double get dim26 => 39;

  @override
  double get dim125 => 188;

  @override
  double get dim45 => 68;

  @override
  double get dim24 => 36;
}
