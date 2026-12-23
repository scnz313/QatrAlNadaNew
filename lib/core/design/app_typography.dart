import 'package:flutter/material.dart';

/// Font pairing tokens separating classical book prose from crisp UI chrome.
class AppTypography {
  AppTypography._();

  /// Modern crisp Arabic UI sans-serif for navigation, badges, search, metadata.
  static const String uiFont = 'IBMPlexSansArabic';

  /// Classical Bulaq-inspired Naskh typeface for book chapters & reading prose.
  static const String classicReadingFont = 'Amiri';

  /// Display calligraphic Ruqaa font reserved for book masthead & ornamental titles.
  static const String displayFont = 'ArefRuqaa';

  static const List<ReadingFontOption> readingFonts = [
    ReadingFontOption(
      family: 'Amiri',
      labelAr: 'أميري',
      subtitleAr: 'نسخ بولاقي أصيل · الأنسب لمتن القطر',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 1.95,
    ),
    ReadingFontOption(
      family: 'ScheherazadeNew',
      labelAr: 'شهرزاد',
      subtitleAr: 'نسخ كلاسيكي واسع لضبط التشكيل',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 2.05,
    ),
    ReadingFontOption(
      family: 'IBMPlexSansArabic',
      labelAr: 'بليكس العربي',
      subtitleAr: 'خط عصري شديد الوضوح للشاشات',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 1.80,
    ),
    ReadingFontOption(
      family: 'Noor',
      labelAr: 'نور حراء',
      subtitleAr: 'خط تقليدي مألوف من الإصدار السابق',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 1.95,
    ),
  ];

  static ReadingFontOption optionFor(String family) {
    return readingFonts.firstWhere(
      (o) => o.family == family,
      orElse: () => readingFonts.first,
    );
  }

  static TextStyle readingBody({
    required String fontFamily,
    required double fontSize,
    required double lineHeight,
    required Color color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      height: lineHeight,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: 0,
    );
  }

  static TextStyle displayTitle({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w700,
    double height = 1.35,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: 0,
    );
  }

  static TextStyle classicalHeading({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w700,
    double height = 1.45,
  }) {
    return TextStyle(
      fontFamily: classicReadingFont,
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: 0,
    );
  }
}

@immutable
class ReadingFontOption {
  final String family;
  final String labelAr;
  final String subtitleAr;
  final String sample;
  final double recommendedLineHeight;

  const ReadingFontOption({
    required this.family,
    required this.labelAr,
    required this.subtitleAr,
    required this.sample,
    required this.recommendedLineHeight,
  });
}
