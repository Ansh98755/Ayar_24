import 'package:ayar_app/ui/ayar_material.dart';

class AyarSpacing {
  const AyarSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 12;
  static const double xl = 32;
  static const double xxl = 40;
}

class AyarRadii {
  const AyarRadii._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AyarSizes {
  const AyarSizes._();

  static const double appBarHeight = 72;
  static const double metalRailWidth = 96;
  static const double metalChipHeight = 56;
  static const double minTouchTarget = 48;
  static const double bottomSpacer = 92;
  static const int refreshCountdownSecs = 15;
  static const double spotCardHeight = 168;
  static const double buySellCardHeight = 140;
  static const double chartVisualHeight = 260;
  static const double chartSkeletonHeight = 320;
  static const double weightCarouselHeight = 240;
  static const double statsCardHeight = 120;
}

class AyarDurations {
  const AyarDurations._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration med = Duration(milliseconds: 260);
  static const Duration shimmer = Duration(milliseconds: 1100);
  static const Duration carousel = Duration(milliseconds: 320);
}

class AyarInsets {
  const AyarInsets._();

  static const EdgeInsets chart = EdgeInsets.fromLTRB(
    28,
    8,
    18,
    28,
  ); // matches design
}
