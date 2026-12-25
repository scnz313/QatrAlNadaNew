import 'package:flutter/material.dart';

/// Four clean, minimal themes modeled directly on the Google Antigravity Mobile app.
enum ReadingThemeMode {
  dark,
  light,
  paper,
  oled,
}

extension ReadingThemeModeMeta on ReadingThemeMode {
  String get id => name;

  String get labelAr {
    switch (this) {
      case ReadingThemeMode.dark:
        return 'داكن';
      case ReadingThemeMode.light:
        return 'فاتح';
      case ReadingThemeMode.paper:
        return 'ورقي';
      case ReadingThemeMode.oled:
        return 'أسود';
    }
  }

  String get subtitleAr {
    switch (this) {
      case ReadingThemeMode.dark:
        return 'مظهر Antigravity الافتراضي';
      case ReadingThemeMode.light:
        return 'أبيض نقي بحدود هادئة';
      case ReadingThemeMode.paper:
        return 'خلفية دافئة للقراءة الطويلة';
      case ReadingThemeMode.oled:
        return 'أسود كامل لشاشات OLED';
    }
  }

  IconData get icon {
    switch (this) {
      case ReadingThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ReadingThemeMode.light:
        return Icons.light_mode_outlined;
      case ReadingThemeMode.paper:
        return Icons.article_outlined;
      case ReadingThemeMode.oled:
        return Icons.contrast_rounded;
    }
  }

  static ReadingThemeMode fromId(String? value) {
    // Gracefully map old v3.0 theme ids.
    switch (value) {
      case 'midnight':
      case 'dark':
        return ReadingThemeMode.dark;
      case 'ivory':
      case 'light':
        return ReadingThemeMode.light;
      case 'parchment':
      case 'sepia':
      case 'paper':
        return ReadingThemeMode.paper;
      case 'oled':
        return ReadingThemeMode.oled;
      default:
        return ReadingThemeMode.dark;
    }
  }
}

/// Neutral architectural palette directly matching Antigravity Mobile (`dashboard.jpg`,
/// `devices.jpg`, `hero.jpg`): monochrome surfaces, hairline borders, calm blue & warm
/// orange status dots, zero decorative gradients or clutter.
@immutable
class AgyPalette extends ThemeExtension<AgyPalette> {
  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color surfacePressed;
  final Color border;
  final Color divider;
  final Color ink;
  final Color readingInk;
  final Color readingInkMatn;
  final Color inkMuted;
  final Color inkSubtle;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color dotBlue;
  final Color dotOrange;
  final Color dotGreen;
  final Color dotPurple;
  final Color dotRed;
  final Color matnSurface;
  final Color matnRule;
  final Color readingRuleQuestion;
  final Color readingRuleAnswer;
  final Color highlightAmber;
  final Color highlightBlue;
  final Color highlightGreen;
  final Color highlightPurple;
  final Color highlightRed;
  final Color searchMatchBg;
  final Color searchMatchInk;
  final bool isDark;

  const AgyPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.surfacePressed,
    required this.border,
    required this.divider,
    required this.ink,
    required this.readingInk,
    required this.readingInkMatn,
    required this.inkMuted,
    required this.inkSubtle,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.dotBlue,
    required this.dotOrange,
    required this.dotGreen,
    required this.dotPurple,
    required this.dotRed,
    required this.matnSurface,
    required this.matnRule,
    required this.readingRuleQuestion,
    required this.readingRuleAnswer,
    required this.highlightAmber,
    required this.highlightBlue,
    required this.highlightGreen,
    required this.highlightPurple,
    required this.highlightRed,
    required this.searchMatchBg,
    required this.searchMatchInk,
    required this.isDark,
  });

  static const AgyPalette dark = AgyPalette(
    canvas: Color(0xFF0A0A0C),
    surface: Color(0xFF141417),
    surfaceElevated: Color(0xFF1C1C20),
    surfacePressed: Color(0xFF26262B),
    border: Color(0xFF27272C),
    divider: Color(0xFF202025),
    ink: Color(0xFFF2F2F5),
    readingInk: Color(0xFFDCDCE2),
    readingInkMatn: Color(0xFFECECF1),
    inkMuted: Color(0xFF9898A1),
    inkSubtle: Color(0xFF63636B),
    accent: Color(0xFF3B82F6),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x263B82F6),
    dotBlue: Color(0xFF4F8FF7),
    dotOrange: Color(0xFFE07A3D),
    dotGreen: Color(0xFF22C55E),
    dotPurple: Color(0xFFA78BFA),
    dotRed: Color(0xFFF87171),
    matnSurface: Color(0xFF121216),
    matnRule: Color(0xFF3A3A44),
    readingRuleQuestion: Color(0x99E07A3D),
    readingRuleAnswer: Color(0x993B82F6),
    highlightAmber: Color(0x38E09F3E),
    highlightBlue: Color(0x383B82F6),
    highlightGreen: Color(0x3622C55E),
    highlightPurple: Color(0x36A78BFA),
    highlightRed: Color(0x34F87171),
    searchMatchBg: Color(0x4D3B82F6),
    searchMatchInk: Color(0xFFFFFFFF),
    isDark: true,
  );

  static const AgyPalette light = AgyPalette(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFF5F5F7),
    surfaceElevated: Color(0xFFFFFFFF),
    surfacePressed: Color(0xFFEBEBEF),
    border: Color(0xFFE4E4E8),
    divider: Color(0xFFEAEAEF),
    ink: Color(0xFF111114),
    readingInk: Color(0xFF1E1E24),
    readingInkMatn: Color(0xFF0E0E12),
    inkMuted: Color(0xFF66666F),
    inkSubtle: Color(0xFF9A9AA3),
    accent: Color(0xFF2563EB),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x182563EB),
    dotBlue: Color(0xFF2563EB),
    dotOrange: Color(0xFFD96B27),
    dotGreen: Color(0xFF16A34A),
    dotPurple: Color(0xFF7C3AED),
    dotRed: Color(0xFFDC2626),
    matnSurface: Color(0xFFF6F6F8),
    matnRule: Color(0xFFC8C8D0),
    readingRuleQuestion: Color(0xB3D96B27),
    readingRuleAnswer: Color(0xB32563EB),
    highlightAmber: Color(0x40EAB308),
    highlightBlue: Color(0x2E2563EB),
    highlightGreen: Color(0x2E16A34A),
    highlightPurple: Color(0x287C3AED),
    highlightRed: Color(0x26DC2626),
    searchMatchBg: Color(0x382563EB),
    searchMatchInk: Color(0xFF0F172A),
    isDark: false,
  );

  static const AgyPalette paper = AgyPalette(
    canvas: Color(0xFFF7F4EE),
    surface: Color(0xFFEEEAE1),
    surfaceElevated: Color(0xFFFAF8F3),
    surfacePressed: Color(0xFFE4DFD4),
    border: Color(0xFFDFD9CC),
    divider: Color(0xFFE6E0D4),
    ink: Color(0xFF1D1A16),
    readingInk: Color(0xFF2A241D),
    readingInkMatn: Color(0xFF16120E),
    inkMuted: Color(0xFF686055),
    inkSubtle: Color(0xFF989083),
    accent: Color(0xFF2563EB),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x182563EB),
    dotBlue: Color(0xFF2563EB),
    dotOrange: Color(0xFFC86426),
    dotGreen: Color(0xFF1E874B),
    dotPurple: Color(0xFF6D28D9),
    dotRed: Color(0xFFB91C1C),
    matnSurface: Color(0xFFF0ECE3),
    matnRule: Color(0xFFC6BDB0),
    readingRuleQuestion: Color(0xB3C86426),
    readingRuleAnswer: Color(0xB32563EB),
    highlightAmber: Color(0x45DDA235),
    highlightBlue: Color(0x2D2563EB),
    highlightGreen: Color(0x2E1E874B),
    highlightPurple: Color(0x296D28D9),
    highlightRed: Color(0x26B91C1C),
    searchMatchBg: Color(0x45DDA235),
    searchMatchInk: Color(0xFF1D1A16),
    isDark: false,
  );

  static const AgyPalette oled = AgyPalette(
    canvas: Color(0xFF000000),
    surface: Color(0xFF0E0E10),
    surfaceElevated: Color(0xFF18181B),
    surfacePressed: Color(0xFF232327),
    border: Color(0xFF222226),
    divider: Color(0xFF1A1A1E),
    ink: Color(0xFFF4F4F6),
    readingInk: Color(0xFFD6D6DC),
    readingInkMatn: Color(0xFFEAEAEF),
    inkMuted: Color(0xFF9696A0),
    inkSubtle: Color(0xFF5F5F68),
    accent: Color(0xFF3B82F6),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x263B82F6),
    dotBlue: Color(0xFF4F8FF7),
    dotOrange: Color(0xFFE07A3D),
    dotGreen: Color(0xFF22C55E),
    dotPurple: Color(0xFFA78BFA),
    dotRed: Color(0xFFF87171),
    matnSurface: Color(0xFF0D0D10),
    matnRule: Color(0xFF36363E),
    readingRuleQuestion: Color(0x99E07A3D),
    readingRuleAnswer: Color(0x993B82F6),
    highlightAmber: Color(0x38E09F3E),
    highlightBlue: Color(0x383B82F6),
    highlightGreen: Color(0x3622C55E),
    highlightPurple: Color(0x36A78BFA),
    highlightRed: Color(0x34F87171),
    searchMatchBg: Color(0x4D3B82F6),
    searchMatchInk: Color(0xFFFFFFFF),
    isDark: true,
  );

  static AgyPalette forMode(ReadingThemeMode mode) {
    switch (mode) {
      case ReadingThemeMode.dark:
        return dark;
      case ReadingThemeMode.light:
        return light;
      case ReadingThemeMode.paper:
        return paper;
      case ReadingThemeMode.oled:
        return oled;
    }
  }

  /// Maps persisted highlight tokens ('amber' | 'blue' | 'green' | 'purple' | 'red'
  /// plus legacy 'sage' | 'rose') cleanly.
  Color highlightColorFor(String token) {
    switch (token) {
      case 'sage':
      case 'green':
        return highlightGreen;
      case 'blue':
        return highlightBlue;
      case 'purple':
        return highlightPurple;
      case 'rose':
      case 'red':
        return highlightRed;
      case 'amber':
      default:
        return highlightAmber;
    }
  }

  Color highlightSwatchFor(String token) {
    switch (token) {
      case 'sage':
      case 'green':
        return dotGreen;
      case 'blue':
        return dotBlue;
      case 'purple':
        return dotPurple;
      case 'rose':
      case 'red':
        return dotRed;
      case 'amber':
      default:
        return dotOrange;
    }
  }

  @override
  AgyPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceElevated,
    Color? surfacePressed,
    Color? border,
    Color? divider,
    Color? ink,
    Color? readingInk,
    Color? readingInkMatn,
    Color? inkMuted,
    Color? inkSubtle,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? dotBlue,
    Color? dotOrange,
    Color? dotGreen,
    Color? dotPurple,
    Color? dotRed,
    Color? matnSurface,
    Color? matnRule,
    Color? readingRuleQuestion,
    Color? readingRuleAnswer,
    Color? highlightAmber,
    Color? highlightBlue,
    Color? highlightGreen,
    Color? highlightPurple,
    Color? highlightRed,
    Color? searchMatchBg,
    Color? searchMatchInk,
    bool? isDark,
  }) {
    return AgyPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfacePressed: surfacePressed ?? this.surfacePressed,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      ink: ink ?? this.ink,
      readingInk: readingInk ?? this.readingInk,
      readingInkMatn: readingInkMatn ?? this.readingInkMatn,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      dotBlue: dotBlue ?? this.dotBlue,
      dotOrange: dotOrange ?? this.dotOrange,
      dotGreen: dotGreen ?? this.dotGreen,
      dotPurple: dotPurple ?? this.dotPurple,
      dotRed: dotRed ?? this.dotRed,
      matnSurface: matnSurface ?? this.matnSurface,
      matnRule: matnRule ?? this.matnRule,
      readingRuleQuestion: readingRuleQuestion ?? this.readingRuleQuestion,
      readingRuleAnswer: readingRuleAnswer ?? this.readingRuleAnswer,
      highlightAmber: highlightAmber ?? this.highlightAmber,
      highlightBlue: highlightBlue ?? this.highlightBlue,
      highlightGreen: highlightGreen ?? this.highlightGreen,
      highlightPurple: highlightPurple ?? this.highlightPurple,
      highlightRed: highlightRed ?? this.highlightRed,
      searchMatchBg: searchMatchBg ?? this.searchMatchBg,
      searchMatchInk: searchMatchInk ?? this.searchMatchInk,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AgyPalette lerp(covariant ThemeExtension<AgyPalette>? other, double t) {
    if (other is! AgyPalette) return this;
    return AgyPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfacePressed: Color.lerp(surfacePressed, other.surfacePressed, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      readingInk: Color.lerp(readingInk, other.readingInk, t)!,
      readingInkMatn: Color.lerp(readingInkMatn, other.readingInkMatn, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      dotBlue: Color.lerp(dotBlue, other.dotBlue, t)!,
      dotOrange: Color.lerp(dotOrange, other.dotOrange, t)!,
      dotGreen: Color.lerp(dotGreen, other.dotGreen, t)!,
      dotPurple: Color.lerp(dotPurple, other.dotPurple, t)!,
      dotRed: Color.lerp(dotRed, other.dotRed, t)!,
      matnSurface: Color.lerp(matnSurface, other.matnSurface, t)!,
      matnRule: Color.lerp(matnRule, other.matnRule, t)!,
      readingRuleQuestion:
          Color.lerp(readingRuleQuestion, other.readingRuleQuestion, t)!,
      readingRuleAnswer:
          Color.lerp(readingRuleAnswer, other.readingRuleAnswer, t)!,
      highlightAmber: Color.lerp(highlightAmber, other.highlightAmber, t)!,
      highlightBlue: Color.lerp(highlightBlue, other.highlightBlue, t)!,
      highlightGreen: Color.lerp(highlightGreen, other.highlightGreen, t)!,
      highlightPurple: Color.lerp(highlightPurple, other.highlightPurple, t)!,
      highlightRed: Color.lerp(highlightRed, other.highlightRed, t)!,
      searchMatchBg: Color.lerp(searchMatchBg, other.searchMatchBg, t)!,
      searchMatchInk: Color.lerp(searchMatchInk, other.searchMatchInk, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension AgyThemeContext on BuildContext {
  AgyPalette get palette =>
      Theme.of(this).extension<AgyPalette>() ?? AgyPalette.dark;
}
