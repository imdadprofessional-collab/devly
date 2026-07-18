import 'package:flutter/material.dart';
import 'tokens.dart';

/// Builds a Material [ThemeData] from a [DevlyPalette]. The dark palette
/// drives the core app; the light palette drives onboarding only (see
/// docs/01-product-strategy.md and the UI/UX concept for why).
ThemeData buildDevlyTheme(DevlyPalette p, Brightness brightness) {
  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: p.accent,
    onPrimary: p.accentInk,
    secondary: p.mint,
    onSecondary: p.mintInk,
    error: p.coral,
    onError: Colors.white,
    surface: p.surface,
    onSurface: p.text,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: p.bg,
    fontFamily: displayFontFamily,
    textTheme: ThemeData(brightness: brightness).textTheme.apply(
          fontFamily: displayFontFamily,
          bodyColor: p.text,
          displayColor: p.text,
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DevlyRadius.lg),
        side: BorderSide(color: p.border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.accentInk,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DevlyRadius.md),
        ),
        textStyle: const TextStyle(
          fontFamily: displayFontFamily,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        side: BorderSide(color: p.border),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DevlyRadius.md),
        ),
      ),
    ),
    dividerColor: p.border,
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: p.surface,
      selectedItemColor: p.accent,
      unselectedItemColor: p.textDim,
    ),
  );
}

extension DevlyThemeContext on BuildContext {
  DevlyPalette get palette =>
      Theme.of(this).brightness == Brightness.dark
          ? DevlyPalette.dark
          : DevlyPalette.light;
}
