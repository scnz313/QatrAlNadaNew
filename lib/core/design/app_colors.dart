import 'package:material_ui/material_ui.dart';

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
        return 'غرفة قراءة داكنة دافئة';
      case ReadingThemeMode.light:
        return 'أبيض نقي أحادي اللون';
      case ReadingThemeMode.paper:
        return 'ورق عاجي دافئ للقراءة الطويلة';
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

/// Calm, monochrome architectural palette defined in `DESIGN.md` — blending
/// Suno/Linear warm dark rooms, Anthropic warm ivory paper, and Threads crisp
/// monochrome chrome. Chromatic colors are reserved strictly for user
/// highlights, semantic status dots, and subtle search match washes.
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

  // Warm dark reading room (Suno + Linear inspired) with soft ivory primary controls.
  static const AgyPalette dark = AgyPalette(
    canvas: Color(0xFF101012),
    surface: Color(0xFF17171A),
    surfaceElevated: Color(0xFF1F1F23),
    surfacePressed: Color(0xFF29292F),
    border: Color(0xFF2A2A30),
    divider: Color(0xFF222227),
    ink: Color(0xFFF7F4EF),
    readingInk: Color(0xFFDFDDD6),
    readingInkMatn: Color(0xFFF0EDE6),
    inkMuted: Color(0xFF9B9891),
    inkSubtle: Color(0xFF696761),
    accent: Color(0xFFF7F4EF),
    onAccent: Color(0xFF101012),
    accentSoft: Color(0x1AF7F4EF),
    dotBlue: Color(0xFF5B93F0),
    dotOrange: Color(0xFFDC7E44),
    dotGreen: Color(0xFF34C068),
    dotPurple: Color(0xFFA78BFA),
    dotRed: Color(0xFFE57373),
    matnSurface: Color(0xFF151518),
    matnRule: Color(0xFF38383F),
    readingRuleQuestion: Color(0x88DC7E44),
    readingRuleAnswer: Color(0x889B9891),
    highlightAmber: Color(0x38E09F3E),
    highlightBlue: Color(0x344F8FF7),
    highlightGreen: Color(0x3422C55E),
    highlightPurple: Color(0x34A78BFA),
    highlightRed: Color(0x34F87171),
    searchMatchBg: Color(0x45E09F3E),
    searchMatchInk: Color(0xFFF7F4EF),
    isDark: true,
  );

  // Crisp monochrome light shell (Threads inspired).
  static const AgyPalette light = AgyPalette(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFF5F5F5),
    surfaceElevated: Color(0xFFFFFFFF),
    surfacePressed: Color(0xFFEBEBEB),
    border: Color(0xFFDFDFDF),
    divider: Color(0xFFEAEAEA),
    ink: Color(0xFF111111),
    readingInk: Color(0xFF1D1D1D),
    readingInkMatn: Color(0xFF090909),
    inkMuted: Color(0xFF5E5E5E),
    inkSubtle: Color(0xFF8E8E8E),
    accent: Color(0xFF111111),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x12111111),
    dotBlue: Color(0xFF2563EB),
    dotOrange: Color(0xFFD06A2B),
    dotGreen: Color(0xFF1B9648),
    dotPurple: Color(0xFF7C3AED),
    dotRed: Color(0xFFCF3030),
    matnSurface: Color(0xFFF6F6F6),
    matnRule: Color(0xFFC8C8C8),
    readingRuleQuestion: Color(0x99D06A2B),
    readingRuleAnswer: Color(0x995E5E5E),
    highlightAmber: Color(0x40EAB308),
    highlightBlue: Color(0x2A2563EB),
    highlightGreen: Color(0x2A16A34A),
    highlightPurple: Color(0x267C3AED),
    highlightRed: Color(0x24DC2626),
    searchMatchBg: Color(0x42EAB308),
    searchMatchInk: Color(0xFF111111),
    isDark: false,
  );

  // Warm ivory editorial paper (Anthropic inspired).
  static const AgyPalette paper = AgyPalette(
    canvas: Color(0xFFFAF9F5),
    surface: Color(0xFFF5F4ED),
    surfaceElevated: Color(0xFFFFFEFA),
    surfacePressed: Color(0xFFEAE8DF),
    border: Color(0xFFDEDCD1),
    divider: Color(0xFFE6E4DA),
    ink: Color(0xFF141413),
    readingInk: Color(0xFF242320),
    readingInkMatn: Color(0xFF141413),
    inkMuted: Color(0xFF5E5D59),
    inkSubtle: Color(0xFF87867F),
    accent: Color(0xFF141413),
    onAccent: Color(0xFFFAF9F5),
    accentSoft: Color(0x12141413),
    dotBlue: Color(0xFF2D68B8),
    dotOrange: Color(0xFFC4683A),
    dotGreen: Color(0xFF2E7D4B),
    dotPurple: Color(0xFF6D28D9),
    dotRed: Color(0xFFB92C2C),
    matnSurface: Color(0xFFF3F1E9),
    matnRule: Color(0xFFC2C0B6),
    readingRuleQuestion: Color(0x99C4683A),
    readingRuleAnswer: Color(0x995E5D59),
    highlightAmber: Color(0x44DDA235),
    highlightBlue: Color(0x282D68B8),
    highlightGreen: Color(0x2A2E7D4B),
    highlightPurple: Color(0x266D28D9),
    highlightRed: Color(0x24B92C2C),
    searchMatchBg: Color(0x48DDA235),
    searchMatchInk: Color(0xFF141413),
    isDark: false,
  );

  // Pure black OLED surface ladder (Linear inspired) with warm ivory controls.
  static const AgyPalette oled = AgyPalette(
    canvas: Color(0xFF000000),
    surface: Color(0xFF0F1011),
    surfaceElevated: Color(0xFF18191B),
    surfacePressed: Color(0xFF23252A),
    border: Color(0xFF23252A),
    divider: Color(0xFF1A1C20),
    ink: Color(0xFFF4F2ED),
    readingInk: Color(0xFFD9D7D0),
    readingInkMatn: Color(0xFFEEECE6),
    inkMuted: Color(0xFF969590),
    inkSubtle: Color(0xFF62615D),
    accent: Color(0xFFF4F2ED),
    onAccent: Color(0xFF000000),
    accentSoft: Color(0x1CF4F2ED),
    dotBlue: Color(0xFF5B93F0),
    dotOrange: Color(0xFFDC7E44),
    dotGreen: Color(0xFF34C068),
    dotPurple: Color(0xFFA78BFA),
    dotRed: Color(0xFFE57373),
    matnSurface: Color(0xFF0D0E10),
    matnRule: Color(0xFF34343A),
    readingRuleQuestion: Color(0x88DC7E44),
    readingRuleAnswer: Color(0x88969590),
    highlightAmber: Color(0x38E09F3E),
    highlightBlue: Color(0x344F8FF7),
    highlightGreen: Color(0x3422C55E),
    highlightPurple: Color(0x34A78BFA),
    highlightRed: Color(0x34F87171),
    searchMatchBg: Color(0x45E09F3E),
    searchMatchInk: Color(0xFFF4F2ED),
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
