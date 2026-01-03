import 'package:flutter/material.dart';

// Primary app palette
const Color kPrimary = Color(0xFF1976D2); // blue 700
const Color kPrimaryVariant = Color(0xFF115293);
const Color kOnPrimary = Colors.white;

// Secondary / accent
const Color kSecondary = Color(0xFF26A69A); // teal
const Color kOnSecondary = Colors.white;

// Status colors
const Color kSuccess = Color(0xFF2E7D32);
const Color kWarning = Color(0xFFF9A825);
const Color kError = Color(0xFFD32F2F);

// Semantic productivity colors
const Color kValueColor = Color(0xFF068441);
const Color kNeutralColor = Color(0xFFFFA500);
const Color kWasteColor = Color(0xFFFF4444);
const Color kScoreColor = Color(0xFF1976D2);

// Surfaces & text
const Color kBackground = Color(0xFFF5F7FA);
const Color kSurface = Colors.white;
const Color kSurfaceDark = Color(0xFF121212);
const Color kAppBarDark = Color(0xFF121212);
const Color kOnBackground = Color(0xFF0F1720);
const Color kOnSurface = Color(0xFF172026);
const Color kTextPrimary = Color(0xFF0B1220);
const Color kTextSecondary = Color(0xFF606B75);

// UI tokens
const Color kCard = Color(0xFFFFFFFF);
const Color kBorder = Color(0xFFE6EAEF);
const Color kDivider = Color(0xFFEEF2F5);
const Color kShadow = Color(0x1A000000);

// Default activity color (used when activity has no custom color)
const Color kDefaultActivityColor = Color(0xFF90CAF9);
// Preset colors used in the activities screen (kept with original hex values)
const Color kPresetGreen = Color(0xFF2E7D32);
const Color kPresetAmber = Color(0xFFFFA000);
const Color kPresetRed = Color(0xFFD32F2F);

// Utility: create a MaterialColor swatch from a single Color
MaterialColor createMaterialColor(Color color) {
  final strengths = <double>[.05];
  final swatch = <int, Color>{};
  final r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) strengths.add(0.1 * i);
  for (var strength in strengths) {
    final ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  }
  // Map conventional material keys
  return MaterialColor(color.value, {
    50: swatch[50]!,
    100: swatch[100]!,
    200: swatch[200]!,
    300: swatch[300]!,
    400: swatch[400]!,
    500: Color(color.value),
    600: swatch[600]!,
    700: swatch[700]!,
    800: swatch[800]!,
    900: swatch[900]!,
  });
}

// Expose a primary swatch to use for ThemeData
final MaterialColor kPrimarySwatch = createMaterialColor(kPrimary);
