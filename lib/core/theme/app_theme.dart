import 'package:flutter/material.dart';
import 'theme_data.dart';

class AppTheme {
  static ThemeData getThemeData(GridLineTheme themeData, {Color? accent}) {
    final primary = accent ?? themeData.accentPrimary;
    final action = primary.computeLuminance() > .18 && primary.computeLuminance() < .24
        ? Color.lerp(primary, Colors.black, .12)!
        : primary;
    final ink = action.computeLuminance() > .18 ? Colors.black : Colors.white;

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final border = BorderSide(color: themeData.border);
    final muted = themeData.textSecondary;
    final surface = themeData.cardBackground;
    final schemeAccent = Color.lerp(primary, Colors.white, .21)!;
    TextStyle display(double size) => TextStyle(
        fontFamily: 'Montserrat',
        fontSize: size,
        letterSpacing: -size * .03,
        fontWeight: FontWeight.w800,
        color: themeData.textPrimary);
    return ThemeData(
      fontFamily: 'Inter',
      splashFactory: InkRipple.splashFactory,
      bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: surface,
          surfaceTintColor: Colors.transparent,
          dragHandleColor: muted,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18)))),
      dialogTheme: DialogThemeData(backgroundColor: surface, shape: shape.copyWith(side: border)),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: themeData.background,
          hintStyle: TextStyle(color: muted),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: border),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: primary, width: 1.5))),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              backgroundColor: action,
              foregroundColor: ink,
              shape: shape,
              textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 14))),
      textButtonTheme:
          TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: schemeAccent, shape: shape)),
      tabBarTheme: TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: muted,
          labelStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 14),
          indicatorColor: primary,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: themeData.border),
      segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
              shape: WidgetStatePropertyAll(shape),
              side: WidgetStatePropertyAll(border),
              foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected) ? ink : muted),
              backgroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected) ? action : surface))),
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primary,
        onPrimary: primary.computeLuminance() > .18 ? Colors.black : Colors.white,
        primaryContainer: accent ?? themeData.accentSecondary,
        secondary: accent ?? themeData.accentTertiary,
        onSecondary:
            (accent ?? themeData.accentTertiary).computeLuminance() > .18 ? Colors.black : Colors.white,
        surface: themeData.cardBackground,
        onSurface: themeData.textPrimary,
        surfaceContainerHighest: Color.lerp(surface, Colors.white, .07),
        surfaceContainer: surface,
        onSurfaceVariant: muted,
        outlineVariant: themeData.border,
        outline: themeData.border,
      ),
      scaffoldBackgroundColor: themeData.background,
      appBarTheme: AppBarTheme(
        backgroundColor: themeData.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: display(20),
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: themeData.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: themeData.border.withValues(alpha: 0.5)),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: display(64),
        displayMedium: display(48),
        headlineLarge: display(32),
        headlineMedium: display(28),
        headlineSmall: display(24),
        titleLarge: display(20),
        titleMedium: TextStyle(
          color: themeData.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
        titleSmall: TextStyle(
          color: themeData.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        bodyLarge: TextStyle(
          color: themeData.textPrimary,
          fontSize: 16,
          letterSpacing: 0.5,
        ),
        bodyMedium: TextStyle(
          color: themeData.textPrimary,
          fontSize: 14,
          letterSpacing: 0.25,
        ),
        bodySmall: TextStyle(
          color: themeData.textSecondary,
          fontSize: 12,
          letterSpacing: 0.4,
        ),
        labelLarge: TextStyle(
          color: themeData.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        labelMedium: TextStyle(
          color: themeData.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
        labelSmall: TextStyle(
          color: themeData.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: themeData.cardBackground,
        selectedItemColor: primary,
        unselectedItemColor: themeData.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: themeData.border.withValues(alpha: 0.3),
        thickness: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: action,
          foregroundColor: ink,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: schemeAccent,
          side: BorderSide(color: primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: themeData.cardBackground,
        selectedColor: primary.withValues(alpha: .28),
        labelStyle: TextStyle(color: themeData.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
