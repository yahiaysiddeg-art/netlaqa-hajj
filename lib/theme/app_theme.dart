import 'package:material_ui/material_ui.dart';

/// Haram-inspired calm emerald and warm sand design system with an optional
/// high-legibility elderly mode.
class AppTheme {
  AppTheme._();

  static const Color emeraldPrimary = Color(0xFF0E6B53);
  static const Color emeraldContainer = Color(0xFFD9F1E8);
  static const Color warmSandSurface = Color(0xFFF7F5F0);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color alertRed = Color(0xFFB42318);
  static const Color warningAmber = Color(0xFFB54708);

  static ThemeData buildLightTheme({required bool elderlyMode}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emeraldPrimary,
      primary: emeraldPrimary,
      secondary: const Color(0xFF8C6D3F),
      error: alertRed,
      surface: warmSandSurface,
    );

    final baseText = Typography.blackMountainView;
    final scale = elderlyMode ? 1.18 : 1.0;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: warmSandSurface,
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: elderlyMode ? Colors.black26 : const Color(0xFFE3DED4),
            width: elderlyMode ? 1.4 : 1.0,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cardSurface,
        foregroundColor: Color(0xFF172B24),
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: baseText.copyWith(
        headlineSmall: baseText.headlineSmall?.copyWith(
          fontSize: 22 * scale,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF132620),
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontSize: 16 * scale,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF132620),
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          fontSize: 14 * scale,
          height: 1.45,
          color: const Color(0xFF283C35),
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontSize: 13.5 * scale,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(0, elderlyMode ? 52 : 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, elderlyMode ? 52 : 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
