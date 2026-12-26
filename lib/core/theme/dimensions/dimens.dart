import 'package:flutter/material.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

abstract final class Dimens {
  const Dimens();

  double get designWidth;
  double get designHeight;
  double get maxContentWidth;
  double get dim1;
  double get dim2;
  double get dim4;
  double get dim6;
  double get dim8;
  double get dim10;
  double get dim12;
  double get dim14;
  double get dim15;
  double get dim16;
  double get dim18;
  double get dim20;
  double get dim22;
  double get dim23;
  double get dim24;
  double get dim25;
  double get dim26;
  double get dim28;
  double get dim30;
  double get dim32;
  double get dim34;
  double get dim37;
  double get dim40;
  double get dim45;
  double get dim48;
  double get dim52;
  double get dim55;
  double get dim63;
  double get dim64;
  double get dim70;
  double get dim74;
  double get dim77;
  double get dim80;
  double get dim92;
  double get dim96;
  double get dim112;
  double get dim125;
  double get dim126;
  double get dim134;
  double get dim144;
  double get dim150;
  double get dim160;
  double get dim200;
  double get dim260;
  double get dim298;

  static const Dimens _mobile = DimensMobile();
  static const Dimens _tablet = DimensTablet();

  factory Dimens.of(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppConstants.tabletBreakpoint
      ? _mobile
      : _tablet;
}

final class DimensMobile extends Dimens {
  const DimensMobile();

  @override
  final double designWidth = 375;
  @override
  double get designHeight => 812;
  @override
  double get maxContentWidth => 600;
  @override
  double get dim1 => 1;
  @override
  double get dim2 => 2;
  @override
  double get dim4 => 4;
  @override
  double get dim6 => 6;
  @override
  final double dim8 = 8;
  @override
  double get dim10 => 10;
  @override
  double get dim12 => 12;
  @override
  double get dim14 => 14;
  @override
  double get dim15 => 15;
  @override
  double get dim16 => 16;
  @override
  double get dim18 => 18;
  @override
  double get dim20 => 20;
  @override
  double get dim22 => 22;
  @override
  double get dim23 => 23;
  @override
  double get dim24 => 24;
  @override
  double get dim25 => 25;
  @override
  double get dim26 => 26;
  @override
  double get dim28 => 28;
  @override
  final double dim30 = 30;
  @override
  double get dim32 => 32;
  @override
  double get dim34 => 34;
  @override
  double get dim37 => 37;
  @override
  double get dim40 => 40;
  @override
  double get dim45 => 45;
  @override
  double get dim48 => 48;
  @override
  double get dim52 => 52;
  @override
  double get dim55 => 55;
  @override
  double get dim63 => 63;
  @override
  double get dim64 => 64;
  @override
  double get dim70 => 70;
  @override
  double get dim74 => 74;
  @override
  double get dim77 => 77;
  @override
  double get dim80 => 80;
  @override
  final double dim92 = 92;
  @override
  double get dim96 => 96;
  @override
  double get dim112 => 112;
  @override
  double get dim125 => 125;
  @override
  double get dim126 => 126;
  @override
  double get dim134 => 134;
  @override
  double get dim144 => 144;
  @override
  double get dim150 => 150;
  @override
  double get dim160 => 160;
  @override
  double get dim200 => 200;
  @override
  double get dim260 => 260;
  @override
  double get dim298 => 298;
}

final class DimensTablet extends Dimens {
  const DimensTablet();

  @override
  final double designWidth = 768;
  @override
  final double designHeight = 1024;
  @override
  double get maxContentWidth => 680;
  @override
  double get dim1 => 1.5;
  @override
  double get dim2 => 3;
  @override
  double get dim4 => 6;
  @override
  double get dim6 => 9;
  @override
  double get dim8 => 12;
  @override
  double get dim10 => 15;
  @override
  double get dim12 => 18;
  @override
  double get dim14 => 21;
  @override
  double get dim15 => 22;
  @override
  double get dim16 => 24;
  @override
  double get dim18 => 27;
  @override
  double get dim20 => 30;
  @override
  double get dim22 => 33;
  @override
  double get dim23 => 34;
  @override
  double get dim24 => 36;
  @override
  double get dim25 => 36;
  @override
  double get dim26 => 39;
  @override
  double get dim28 => 42;
  @override
  final double dim30 = 45;
  @override
  double get dim32 => 48;
  @override
  double get dim34 => 50;
  @override
  double get dim37 => 54;
  @override
  double get dim40 => 56;
  @override
  double get dim45 => 68;
  @override
  double get dim48 => 70;
  @override
  double get dim52 => 72;
  @override
  double get dim55 => 83;
  @override
  double get dim63 => 84;
  @override
  double get dim64 => 80;
  @override
  double get dim70 => 98;
  @override
  double get dim74 => 96;
  @override
  double get dim77 => 110;
  @override
  double get dim80 => 112;
  @override
  double get dim92 => 128;
  @override
  double get dim96 => 132;
  @override
  double get dim112 => 156;
  @override
  double get dim125 => 188;
  @override
  double get dim126 => 176;
  @override
  double get dim134 => 186;
  @override
  double get dim144 => 198;
  @override
  double get dim150 => 280;
  @override
  double get dim160 => 224;
  @override
  double get dim200 => 344;
  @override
  double get dim260 => 350;
  @override
  double get dim298 => 400;
}
