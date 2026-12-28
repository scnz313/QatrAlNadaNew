import 'package:material_ui/material_ui.dart';

/// Unified 4pt spatial scale, corner radii, and responsive reading widths.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  /// Optimal editorial measure for extended Arabic reading on tablets/web.
  static const double maxReaderContentWidth = 720;

  /// Comfortable shell content width for Home / Search / Library / Settings.
  static const double maxShellContentWidth = 840;

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius heroRadius = BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius sheetTopRadius =
      BorderRadius.vertical(top: Radius.circular(radiusXl));
}
