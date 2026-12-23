import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds a complete Material 3 [ThemeData] bound to a [QatrPalette].
ThemeData buildQatrTheme(ReadingThemeMode mode) {
  final p = QatrPalette.forMode(mode);
  final brightness = p.isDark ? Brightness.dark : Brightness.light;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: p.dewInk,
    onPrimary: p.onDewInk,
    primaryContainer: p.dewWash,
    onPrimaryContainer: p.dewInk,
    secondary: p.matnRubric,
    onSecondary: p.isDark ? const Color(0xFF1F1210) : Colors.white,
    secondaryContainer: p.matnWash,
    onSecondaryContainer: p.matnRubric,
    tertiary: p.brassAccent,
    onTertiary: p.isDark ? const Color(0xFF1E180B) : Colors.white,
    tertiaryContainer: p.brassWash,
    onTertiaryContainer: p.ink,
    error: p.isDark ? const Color(0xFFE58A7E) : const Color(0xFFA0342A),
    onError: p.isDark ? const Color(0xFF280D0A) : Colors.white,
    surface: p.canvas,
    onSurface: p.ink,
    onSurfaceVariant: p.inkMuted,
    surfaceContainerLowest: p.surfaceElevated,
    surfaceContainerLow: p.surface,
    surfaceContainer: p.surfaceSunken,
    surfaceContainerHigh: p.surfaceElevated,
    surfaceContainerHighest: p.surfaceSunken,
    outline: p.hairline,
    outlineVariant: p.hairline.withValues(alpha: 0.7),
    shadow: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.08),
    scrim: Colors.black.withValues(alpha: 0.45),
    inverseSurface: p.ink,
    onInverseSurface: p.canvas,
    inversePrimary: p.dewWash,
  );

  final baseTextTheme = TextTheme(
    displayLarge: AppTypography.displayTitle(fontSize: 34, color: p.ink),
    displayMedium: AppTypography.displayTitle(fontSize: 28, color: p.ink),
    headlineLarge: AppTypography.classicalHeading(fontSize: 26, color: p.ink),
    headlineMedium: AppTypography.classicalHeading(fontSize: 22, color: p.ink),
    headlineSmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      color: p.ink,
      height: 1.4,
    ),
    titleLarge: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: p.ink,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: p.ink,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: p.inkMuted,
      height: 1.35,
    ),
    bodyLarge: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 15.5,
      fontWeight: FontWeight.w400,
      color: p.ink,
      height: 1.65,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: p.ink,
      height: 1.6,
    ),
    bodySmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 12.5,
      fontWeight: FontWeight.w400,
      color: p.inkMuted,
      height: 1.45,
    ),
    labelLarge: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: p.ink,
      height: 1.2,
    ),
    labelMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: p.inkMuted,
      height: 1.2,
    ),
    labelSmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: p.inkSubtle,
      height: 1.2,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: AppTypography.uiFont,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: p.canvas,
    textTheme: baseTextTheme,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: p.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: p.ink,
      ),
      iconTheme: IconThemeData(color: p.ink, size: 22),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.cardRadius,
        side: BorderSide(color: p.hairline, width: 1),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.hairline,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.dewInk,
        foregroundColor: p.onDewInk,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.dewInk,
        side: BorderSide(color: p.dewInk.withValues(alpha: 0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        textStyle: const TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.dewInk,
        textStyle: const TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surfaceElevated,
      hintStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        color: p.inkSubtle,
        fontSize: 14.5,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: p.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: p.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: BorderSide(color: p.dewInk, width: 1.4),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.dewWash,
      side: BorderSide(color: p.hairline),
      labelStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: p.ink,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surfaceElevated,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.dewWash,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? p.dewInk : p.inkSubtle,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 23,
          color: selected ? p.dewInk : p.inkSubtle,
        );
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.sheetTopRadius,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.dewInk,
      inactiveTrackColor: p.hairline,
      thumbColor: p.dewInk,
      overlayColor: p.dewInk.withValues(alpha: 0.14),
      trackHeight: 3.5,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? p.onDewInk : p.inkSubtle;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? p.dewInk : p.surfaceSunken;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? p.dewInk : p.hairline;
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.isDark ? p.surfaceElevated : const Color(0xFF1F272B),
      contentTextStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 13.5,
        color: p.isDark ? p.ink : const Color(0xFFF6F0E2),
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: p.hairline),
      ),
    ),
  );
}
