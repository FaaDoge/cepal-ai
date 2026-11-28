import 'package:flutter/material.dart';

/// Tokens oficiales de diseño VidSana (design.md & Stitch Screens).
/// Paleta Berry (#902C4E) + Lime (#D4E990 con texto #2F3B12) + Warm Neutral (#FAF7F5).
class CepalThemeTokens {
  const CepalThemeTokens._();

  // Brand Berry
  static const Color berry = Color(0xFF902C4E);
  static const Color berryHover = Color(0xFF7A2442);
  static const Color berryActive = Color(0xFF631D36);
  static const Color berryContainer = Color(0xFFF6E1E8);
  static const Color berrySubtle = Color(0xFFFBF2F5);
  static const Color berryDark = Color(0xFFA93D63);

  // Brand Lime (SIEMPRE con texto dark olive #2F3B12)
  static const Color lime = Color(0xFFD4E990);
  static const Color limeHover = Color(0xFFBDD86A);
  static const Color limeSubtle = Color(0xFFF1F8D6);
  static const Color onLimeText = Color(0xFF2F3B12);

  // Light Mode Warm Neutrals
  static const Color canvasLight = Color(0xFFFAF7F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFFDFBFA);
  static const Color surfaceSunkenLight = Color(0xFFF3EEEB);
  static const Color outlineSubtleLight = Color(0xFFE7E0DC);
  static const Color outlineDefaultLight = Color(0xFF8C807A);
  static const Color onSurfaceLight = Color(0xFF1F1A18);
  static const Color onSurfaceSecondaryLight = Color(0xFF5E544F);
  static const Color onSurfaceTertiaryLight = Color(0xFF756A64);

  // Dark Mode Warm Charcoal (Bodega / Turno nocturno)
  static const Color canvasDark = Color(0xFF141110);
  static const Color surfaceDark = Color(0xFF1E1918);
  static const Color surfaceElevatedDark = Color(0xFF292321);
  static const Color surfaceSunkenDark = Color(0xFF2E2724);
  static const Color outlineSubtleDark = Color(0xFF38302D);
  static const Color onSurfaceDark = Color(0xFFF5F0EC);
  static const Color onSurfaceSecondaryDark = Color(0xFFC4B9B3);
  static const Color onSurfaceTertiaryDark = Color(0xFF9D918B);

  // Status Semaphore Families
  static const Color success = Color(0xFF1E7A4C);
  static const Color successBg = Color(0xFFE8F5EE);
  static const Color successBorder = Color(0xFFA6D9BC);
  static const Color successText = Color(0xFF16603B);

  static const Color warning = Color(0xFF9A5B00);
  static const Color warningBg = Color(0xFFFEF4E2);
  static const Color warningBorder = Color(0xFFF5CF8A);
  static const Color warningText = Color(0xFF7A4800);

  static const Color error = Color(0xFFB42318);
  static const Color errorBg = Color(0xFFFDECEA);
  static const Color errorBorder = Color(0xFFF4B4AE);
  static const Color errorText = Color(0xFF912018);

  static const Color info = Color(0xFF1F5FA8);
  static const Color infoBg = Color(0xFFEAF2FB);
  static const Color infoBorder = Color(0xFFA9C8EE);
  static const Color infoText = Color(0xFF184B85);

  // Shapes & Radii (Pill rounded-full para botones y chips)
  static const BorderRadius pillRadius = BorderRadius.all(Radius.circular(9999));
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(24));
  static const BorderRadius innerCardRadius = BorderRadius.all(Radius.circular(16));

  static ThemeData buildTheme({required bool isDark}) {
    final primary = isDark ? berryDark : berry;
    final canvas = isDark ? canvasDark : canvasLight;
    final surface = isDark ? surfaceDark : surfaceLight;
    final onSurface = isDark ? onSurfaceDark : onSurfaceLight;

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Mulish',
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: Colors.white,
        secondary: lime,
        onSecondary: onLimeText,
        error: error,
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
      ),
    );
  }
}
