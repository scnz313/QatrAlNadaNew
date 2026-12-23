import 'package:flutter/material.dart';

/// The four carefully calibrated literary reading palettes of Qatr al-Nada v3.0.
enum ReadingThemeMode {
  parchment,
  ivory,
  sepia,
  midnight,
}

extension ReadingThemeModeMeta on ReadingThemeMode {
  String get id => name;

  String get labelAr {
    switch (this) {
      case ReadingThemeMode.parchment:
        return 'رَقّ';
      case ReadingThemeMode.ivory:
        return 'عاج';
      case ReadingThemeMode.sepia:
        return 'سُمرَة';
      case ReadingThemeMode.midnight:
        return 'لَيل';
    }
  }

  String get subtitleAr {
    switch (this) {
      case ReadingThemeMode.parchment:
        return 'ورق قطني دافئ';
      case ReadingThemeMode.ivory:
        return 'نهاري نقي';
      case ReadingThemeMode.sepia:
        return 'مخطوط كلاسيكي';
      case ReadingThemeMode.midnight:
        return 'قراءة ليلية هادئة';
    }
  }

  IconData get icon {
    switch (this) {
      case ReadingThemeMode.parchment:
        return Icons.menu_book_rounded;
      case ReadingThemeMode.ivory:
        return Icons.wb_sunny_outlined;
      case ReadingThemeMode.sepia:
        return Icons.auto_stories_outlined;
      case ReadingThemeMode.midnight:
        return Icons.dark_mode_outlined;
    }
  }

  static ReadingThemeMode fromId(String? value) {
    return ReadingThemeMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ReadingThemeMode.parchment,
    );
  }
}

/// Semantic color extension inspired by Mamluk Cairo manuscripts and the Bulaq Press.
///
/// Key signature accents:
/// - Lapis-Teal (`dewInk`) evoking "drops of dew" (قطر الندى) and Nile scholarly calm.
/// - Vermilion rubrication (`matnRubric`) echoing classic manuscript *taḥmīr* used to
///   mark the original *Matn* apart from *Sharḥ*.
/// - Burnished brass (`brassAccent`) for ultra-fine dividers and geometric rosettes.
@immutable
class QatrPalette extends ThemeExtension<QatrPalette> {
  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSunken;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color dewInk;
  final Color onDewInk;
  final Color dewWash;
  final Color matnRubric;
  final Color matnWash;
  final Color matnBorder;
  final Color brassAccent;
  final Color brassWash;
  final Color hairline;
  final Color highlightAmber;
  final Color highlightSage;
  final Color highlightRose;
  final Color searchMatchBg;
  final Color searchMatchInk;
  final Color paperGrain;
  final Color heroStart;
  final Color heroEnd;
  final Color heroInk;
  final Color heroMuted;
  final bool isDark;

  const QatrPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSunken,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.dewInk,
    required this.onDewInk,
    required this.dewWash,
    required this.matnRubric,
    required this.matnWash,
    required this.matnBorder,
    required this.brassAccent,
    required this.brassWash,
    required this.hairline,
    required this.highlightAmber,
    required this.highlightSage,
    required this.highlightRose,
    required this.searchMatchBg,
    required this.searchMatchInk,
    required this.paperGrain,
    required this.heroStart,
    required this.heroEnd,
    required this.heroInk,
    required this.heroMuted,
    required this.isDark,
  });

  static const QatrPalette parchment = QatrPalette(
    canvas: Color(0xFFF6F0E2),
    surface: Color(0xFFFBF7EE),
    surfaceElevated: Color(0xFFFFFCF6),
    surfaceSunken: Color(0xFFECE3CF),
    ink: Color(0xFF231C14),
    inkMuted: Color(0xFF5A4E3F),
    inkSubtle: Color(0xFF837563),
    dewInk: Color(0xFF124E57),
    onDewInk: Color(0xFFFAF6EC),
    dewWash: Color(0xFFE3ECEB),
    matnRubric: Color(0xFF8A3527),
    matnWash: Color(0xFFF2E6DC),
    matnBorder: Color(0xFFC99D8E),
    brassAccent: Color(0xFFAE8134),
    brassWash: Color(0xFFF1E6CF),
    hairline: Color(0xFFDDD2BC),
    highlightAmber: Color(0x52D8A23B),
    highlightSage: Color(0x47498C78),
    highlightRose: Color(0x45B5564C),
    searchMatchBg: Color(0x5CE0B04C),
    searchMatchInk: Color(0xFF1B140C),
    paperGrain: Color(0x0B4A3820),
    heroStart: Color(0xFF103F47),
    heroEnd: Color(0xFF195862),
    heroInk: Color(0xFFF8F2E4),
    heroMuted: Color(0xFFD7CBAF),
    isDark: false,
  );

  static const QatrPalette ivory = QatrPalette(
    canvas: Color(0xFFFBFAF6),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF2EFE8),
    ink: Color(0xFF1B1A17),
    inkMuted: Color(0xFF565148),
    inkSubtle: Color(0xFF80796D),
    dewInk: Color(0xFF0E4952),
    onDewInk: Color(0xFFFFFFFF),
    dewWash: Color(0xFFE6EFF0),
    matnRubric: Color(0xFF862F22),
    matnWash: Color(0xFFF8EEEA),
    matnBorder: Color(0xFFD6B0A4),
    brassAccent: Color(0xFFA67B2E),
    brassWash: Color(0xFFF5EFE0),
    hairline: Color(0xFFE5DFD3),
    highlightAmber: Color(0x4DDCA83E),
    highlightSage: Color(0x40428571),
    highlightRose: Color(0x40B85348),
    searchMatchBg: Color(0x55E5B44D),
    searchMatchInk: Color(0xFF18140E),
    paperGrain: Color(0x04000000),
    heroStart: Color(0xFF0C3E46),
    heroEnd: Color(0xFF165B66),
    heroInk: Color(0xFFFDFBF6),
    heroMuted: Color(0xFFD5E1E0),
    isDark: false,
  );

  static const QatrPalette sepia = QatrPalette(
    canvas: Color(0xFFECE0C8),
    surface: Color(0xFFF4EBD8),
    surfaceElevated: Color(0xFFF8F1E1),
    surfaceSunken: Color(0xFFE0D1B4),
    ink: Color(0xFF2D2116),
    inkMuted: Color(0xFF624E3B),
    inkSubtle: Color(0xFF85705A),
    dewInk: Color(0xFF1D4C4F),
    onDewInk: Color(0xFFF6EFE0),
    dewWash: Color(0xFFDCE5DF),
    matnRubric: Color(0xFF7B2F22),
    matnWash: Color(0xFFE8D7C7),
    matnBorder: Color(0xFFBC9281),
    brassAccent: Color(0xFF9C712B),
    brassWash: Color(0xFFE8D9BB),
    hairline: Color(0xFFD2C1A3),
    highlightAmber: Color(0x57CC9333),
    highlightSage: Color(0x4A3F7F6C),
    highlightRose: Color(0x4AA84C42),
    searchMatchBg: Color(0x63D69F3A),
    searchMatchInk: Color(0xFF21170E),
    paperGrain: Color(0x104B3418),
    heroStart: Color(0xFF2B2118),
    heroEnd: Color(0xFF433223),
    heroInk: Color(0xFFF6EBDA),
    heroMuted: Color(0xFFD6C2A3),
    isDark: false,
  );

  static const QatrPalette midnight = QatrPalette(
    canvas: Color(0xFF111518),
    surface: Color(0xFF181E23),
    surfaceElevated: Color(0xFF1F272D),
    surfaceSunken: Color(0xFF0C1012),
    ink: Color(0xFFE8DFCE),
    inkMuted: Color(0xFFB5AA98),
    inkSubtle: Color(0xFF82796A),
    dewInk: Color(0xFF6FBAC4),
    onDewInk: Color(0xFF0D1D20),
    dewWash: Color(0xFF1B2E32),
    matnRubric: Color(0xFFDC9179),
    matnWash: Color(0xFF271F1D),
    matnBorder: Color(0xFF6B4339),
    brassAccent: Color(0xFFD1A95E),
    brassWash: Color(0xFF292418),
    hairline: Color(0xFF2A3239),
    highlightAmber: Color(0x45D1A44B),
    highlightSage: Color(0x4563AF9B),
    highlightRose: Color(0x45D1756B),
    searchMatchBg: Color(0x5CD1A95E),
    searchMatchInk: Color(0xFFFFF6E4),
    paperGrain: Color(0x06FFFFFF),
    heroStart: Color(0xFF12272D),
    heroEnd: Color(0xFF1B3A42),
    heroInk: Color(0xFFF2E9D8),
    heroMuted: Color(0xFF9EB9BE),
    isDark: true,
  );

  static QatrPalette forMode(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.parchment:
        return parchment;
      case ReadingThemeMode.ivory:
        return ivory;
      case ReadingThemeMode.sepia:
        return sepia;
      case ReadingThemeMode.midnight:
        return midnight;
    }
  }

  Color highlightColorFor(String token) {
    switch (token) {
      case 'sage':
        return highlightSage;
      case 'rose':
        return highlightRose;
      case 'amber':
      default:
        return highlightAmber;
    }
  }

  Color highlightSwatchFor(String token) {
    switch (token) {
      case 'sage':
        return isDark ? const Color(0xFF63AF9B) : const Color(0xFF3E806D);
      case 'rose':
        return isDark ? const Color(0xFFD1756B) : const Color(0xFFB34F46);
      case 'amber':
      default:
        return isDark ? const Color(0xFFD6AA52) : const Color(0xFFC8912E);
    }
  }

  @override
  QatrPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSunken,
    Color? ink,
    Color? inkMuted,
    Color? inkSubtle,
    Color? dewInk,
    Color? onDewInk,
    Color? dewWash,
    Color? matnRubric,
    Color? matnWash,
    Color? matnBorder,
    Color? brassAccent,
    Color? brassWash,
    Color? hairline,
    Color? highlightAmber,
    Color? highlightSage,
    Color? highlightRose,
    Color? searchMatchBg,
    Color? searchMatchInk,
    Color? paperGrain,
    Color? heroStart,
    Color? heroEnd,
    Color? heroInk,
    Color? heroMuted,
    bool? isDark,
  }) {
    return QatrPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      dewInk: dewInk ?? this.dewInk,
      onDewInk: onDewInk ?? this.onDewInk,
      dewWash: dewWash ?? this.dewWash,
      matnRubric: matnRubric ?? this.matnRubric,
      matnWash: matnWash ?? this.matnWash,
      matnBorder: matnBorder ?? this.matnBorder,
      brassAccent: brassAccent ?? this.brassAccent,
      brassWash: brassWash ?? this.brassWash,
      hairline: hairline ?? this.hairline,
      highlightAmber: highlightAmber ?? this.highlightAmber,
      highlightSage: highlightSage ?? this.highlightSage,
      highlightRose: highlightRose ?? this.highlightRose,
      searchMatchBg: searchMatchBg ?? this.searchMatchBg,
      searchMatchInk: searchMatchInk ?? this.searchMatchInk,
      paperGrain: paperGrain ?? this.paperGrain,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroInk: heroInk ?? this.heroInk,
      heroMuted: heroMuted ?? this.heroMuted,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  QatrPalette lerp(covariant ThemeExtension<QatrPalette>? other, double t) {
    if (other is! QatrPalette) return this;
    return QatrPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      dewInk: Color.lerp(dewInk, other.dewInk, t)!,
      onDewInk: Color.lerp(onDewInk, other.onDewInk, t)!,
      dewWash: Color.lerp(dewWash, other.dewWash, t)!,
      matnRubric: Color.lerp(matnRubric, other.matnRubric, t)!,
      matnWash: Color.lerp(matnWash, other.matnWash, t)!,
      matnBorder: Color.lerp(matnBorder, other.matnBorder, t)!,
      brassAccent: Color.lerp(brassAccent, other.brassAccent, t)!,
      brassWash: Color.lerp(brassWash, other.brassWash, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      highlightAmber: Color.lerp(highlightAmber, other.highlightAmber, t)!,
      highlightSage: Color.lerp(highlightSage, other.highlightSage, t)!,
      highlightRose: Color.lerp(highlightRose, other.highlightRose, t)!,
      searchMatchBg: Color.lerp(searchMatchBg, other.searchMatchBg, t)!,
      searchMatchInk: Color.lerp(searchMatchInk, other.searchMatchInk, t)!,
      paperGrain: Color.lerp(paperGrain, other.paperGrain, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      heroInk: Color.lerp(heroInk, other.heroInk, t)!,
      heroMuted: Color.lerp(heroMuted, other.heroMuted, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension QatrThemeContext on BuildContext {
  QatrPalette get palette =>
      Theme.of(this).extension<QatrPalette>() ?? QatrPalette.parchment;
}
