import 'package:flutter/material.dart';

/// Clean, restrained typography system pairing crisp UI sans with classical Arabic reading fonts.
class AppTypography {
  AppTypography._();

  /// Neutral sans-serif UI chrome matching Antigravity Mobile's crisp hierarchy.
  static const String uiFont = 'IBMPlexSansArabic';

  /// Default reading font for vowelled classical Arabic prose.
  static const String classicReadingFont = 'Amiri';

  static const List<ReadingFontOption> readingFonts = [
    ReadingFontOption(
      family: 'Amiri',
      labelAr: 'أميري',
      subtitleAr: 'نسخ واضح مناسب للتشكيل',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 1.95,
    ),
    ReadingFontOption(
      family: 'ScheherazadeNew',
      labelAr: 'شهرزاد',
      subtitleAr: 'تشكيل مريح ومساحات أوسع',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 2.05,
    ),
    ReadingFontOption(
      family: 'IBMPlexSansArabic',
      labelAr: 'بليكس العربي',
      subtitleAr: 'خط حديث للشاشات',
      sample: 'الكَلِمَةُ قَوْلٌ مُفْرَدٌ',
      recommendedLineHeight: 1.80,
    ),
    ReadingFontOption(
      family: 'Noor',
      labelAr: 'نور حراء',
      subtitleAr: 'خط تقليدي من الإصدار السابق',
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

  static TextStyle classicalHeading({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w700,
    double height = 1.4,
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
