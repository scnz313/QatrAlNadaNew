import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds a crisp, zero-clutter Material 3 theme modeled on Google Antigravity Mobile.
ThemeData buildQatrTheme(ReadingThemeMode mode) {
  final p = AgyPalette.forMode(mode);
  final brightness = p.isDark ? Brightness.dark : Brightness.light;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    primaryContainer: p.accentSoft,
    onPrimaryContainer: p.accent,
    secondary: p.inkMuted,
    onSecondary: p.canvas,
    secondaryContainer: p.surfaceElevated,
    onSecondaryContainer: p.ink,
    tertiary: p.dotOrange,
    onTertiary: Colors.white,
    error: p.isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626),
    onError: Colors.white,
    surface: p.canvas,
    onSurface: p.ink,
    onSurfaceVariant: p.inkMuted,
    surfaceContainerLowest: p.canvas,
    surfaceContainerLow: p.surface,
    surfaceContainer: p.surfaceElevated,
    surfaceContainerHigh: p.surfaceElevated,
    surfaceContainerHighest: p.surfacePressed,
    outline: p.border,
    outlineVariant: p.divider,
    shadow: Colors.black.withValues(alpha: p.isDark ? 0.5 : 0.08),
    scrim: Colors.black.withValues(alpha: 0.6),
    inverseSurface: p.ink,
    onInverseSurface: p.canvas,
    inversePrimary: p.accent,
  );

  final textTheme = TextTheme(
    headlineMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: p.ink,
      height: 1.35,
    ),
    headlineSmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: p.ink,
      height: 1.35,
    ),
    titleLarge: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 16.5,
      fontWeight: FontWeight.w600,
      color: p.ink,
      height: 1.35,
    ),
    titleMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: p.ink,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: p.inkMuted,
      height: 1.35,
    ),
    bodyLarge: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: p.ink,
      height: 1.55,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: p.ink,
      height: 1.55,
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
    ),
    labelMedium: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: p.inkMuted,
    ),
    labelSmall: TextStyle(
      fontFamily: AppTypography.uiFont,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: p.inkSubtle,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: AppTypography.uiFont,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: p.canvas,
    textTheme: textTheme,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle:
          p.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 16.5,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      iconTheme: IconThemeData(color: p.ink, size: 20),
    ),
    dividerTheme: DividerThemeData(
      color: p.divider,
      thickness: 0.75,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accent,
        textStyle: const TextStyle(
          fontFamily: AppTypography.uiFont,
          fontSize: 13.5,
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
        fontSize: 14,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        borderSide: BorderSide(color: p.accent, width: 1.2),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accent,
      inactiveTrackColor: p.border,
      thumbColor: p.ink,
      overlayColor: p.accent.withValues(alpha: 0.14),
      trackHeight: 3,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? Colors.white : p.inkMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? p.accent : p.surfacePressed;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? p.accent : p.border;
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.border),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surfaceElevated,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: p.isDark ? 0.55 : 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.border),
      ),
      textStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 14,
        color: p.ink,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.surfaceElevated,
      contentTextStyle: TextStyle(
        fontFamily: AppTypography.uiFont,
        fontSize: 13.5,
        color: p.ink,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.border),
      ),
    ),
  );
}
