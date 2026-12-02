import 'package:flutter/material.dart';

import 'sbo_theme.dart';

/// Font sizes for the Material 3 tab layouts, before system text scaling.
abstract final class AppFontSize {
  static const double appBarTitle = 20;
  static const double heading = 18;
  static const double body = 14;
  static const double label = 14;
  static const double caption = 13;
  static const double badgeNumber = 24;
  static const double balanceAmount = 28;
  static const double resultNumber = 48;
}

/// Material 3 theme foundation for Konbaung 2D App.
///
/// Designed for non-tech-savvy users: warm high-contrast palette, obvious card
/// boundaries, and generous touch targets. Individual screens are migrated
/// incrementally — this file only defines app-wide defaults.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Pyidaungsu';
  static const double insetCardRadius = 12;
  static const Color mainTabTextColor = Color(0xFF1F1916);
  static const Color mainTabOutlineColor = Color(0xFFE8DFD8);

  static ThemeData get mainTab {
    final theme = light;
    return theme.copyWith(
      colorScheme: theme.colorScheme.copyWith(
        onSurface: mainTabTextColor,
        onSurfaceVariant: const Color(0xFF6E625A),
        outlineVariant: mainTabOutlineColor,
      ),
      textTheme: theme.textTheme.apply(
        bodyColor: mainTabTextColor,
        displayColor: mainTabTextColor,
      ),
      cardTheme: theme.cardTheme.copyWith(
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: mainTabOutlineColor),
        ),
      ),
    );
  }

  static ColorScheme get lightColorScheme =>
      ColorScheme.fromSeed(
        seedColor: primaryColor,
        // Fidelity keeps generated tones close to the brand seed.
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: primaryColor,
        onPrimary: Colors.white,
        surface: surfaceColor,
        onSurface: const Color(0xFF1F1B19),
        surfaceContainerLowest: cardColor,
        outlineVariant: cardBorderColor,
      );

  static ThemeData get light {
    final scheme = lightColorScheme;

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: surfaceColor,
      canvasColor: surfaceColor,
      cardColor: cardColor,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,

      // Kept identical to the previous theme so existing screens look the same.
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),

      // White cards with a subtle border so boundaries are obvious on the
      // warm off-white background.
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: Colors.black12,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: cardBorderColor),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: cardBorderColor,
        thickness: 1,
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
      ),

      dialogTheme: const DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
