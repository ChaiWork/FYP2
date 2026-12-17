import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'carebeacon_tokens.dart';

/// Builds the CareBeacon Material 3 ThemeData faithful to the Figma Design System.
///
/// Uses `Source Serif 4` for display/screen headings, `Atkinson Hyperlegible` for
/// high-legibility clinical body & tabular vital numerals, and `IBM Plex Mono` for
/// pairing codes and clinical reference IDs.
class CareBeaconTheme {
  const CareBeaconTheme._();

  static TextStyle displayTitle({Color color = CareBeaconColors.inkPrimary}) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontSize: 28,
        height: 1.22,
        fontWeight: FontWeight.w600,
        color: color,
      );
    }
    return GoogleFonts.sourceSerif4(
      fontSize: 28,
      height: 1.22,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle screenTitle({Color color = CareBeaconColors.inkPrimary}) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontSize: 22,
        height: 1.28,
        fontWeight: FontWeight.w600,
        color: color,
      );
    }
    return GoogleFonts.sourceSerif4(
      fontSize: 22,
      height: 1.28,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle vitalNumber({
    double fontSize = 26,
    Color color = CareBeaconColors.inkPrimary,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontSize: fontSize,
        height: 1.15,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
    }
    return GoogleFonts.atkinsonHyperlegible(
      fontSize: fontSize,
      height: 1.15,
      fontWeight: FontWeight.w700,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle monoCode({
    double fontSize = 22,
    Color color = CareBeaconColors.pine,
  }) {
    if (!GoogleFonts.config.allowRuntimeFetching) {
      return TextStyle(
        fontSize: fontSize,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
    }
    return GoogleFonts.ibmPlexMono(
      fontSize: fontSize,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light({bool useSystemFontsForTest = false}) {
    final baseTextTheme = useSystemFontsForTest
        ? ThemeData.light().textTheme
        : GoogleFonts.atkinsonHyperlegibleTextTheme();

    final textTheme = baseTextTheme.copyWith(
      headlineLarge: (useSystemFontsForTest
              ? const TextStyle()
              : GoogleFonts.sourceSerif4())
          .copyWith(
        fontSize: 28,
        height: 1.22,
        fontWeight: FontWeight.w600,
        color: CareBeaconColors.inkPrimary,
      ),
      headlineMedium: (useSystemFontsForTest
              ? const TextStyle()
              : GoogleFonts.sourceSerif4())
          .copyWith(
        fontSize: 22,
        height: 1.28,
        fontWeight: FontWeight.w600,
        color: CareBeaconColors.inkPrimary,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: CareBeaconColors.inkPrimary,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: CareBeaconColors.inkPrimary,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.45,
        color: CareBeaconColors.inkPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 15,
        height: 1.45,
        color: CareBeaconColors.inkPrimary,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 14,
        height: 1.4,
        color: CareBeaconColors.inkMuted,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: CareBeaconColors.inkPrimary,
      ),
      labelMedium: baseTextTheme.labelMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: CareBeaconColors.inkMuted,
      ),
    );

    const colorScheme = ColorScheme.light(
      primary: CareBeaconColors.pine,
      onPrimary: Colors.white,
      primaryContainer: CareBeaconColors.pineSoft,
      onPrimaryContainer: CareBeaconColors.pine,
      secondary: CareBeaconColors.pineAccent,
      onSecondary: Colors.white,
      surface: CareBeaconColors.surface,
      onSurface: CareBeaconColors.inkPrimary,
      onSurfaceVariant: CareBeaconColors.inkMuted,
      error: CareBeaconColors.highRisk,
      onError: Colors.white,
      outline: CareBeaconColors.border,
      outlineVariant: CareBeaconColors.subtleWell,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CareBeaconColors.canvas,
      textTheme: textTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: CareBeaconColors.pine,
        selectionHandleColor: CareBeaconColors.pine,
        selectionColor: CareBeaconColors.pine.withValues(alpha: 0.25),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: CareBeaconColors.canvas,
        foregroundColor: CareBeaconColors.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: CareBeaconColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: CareBeaconRadii.cardBorder,
          side: const BorderSide(color: CareBeaconColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CareBeaconColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(
          color: CareBeaconColors.inkMuted,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(
          color: CareBeaconColors.inkSubtle,
          fontSize: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: CareBeaconRadii.inputBorder,
          borderSide: const BorderSide(color: CareBeaconColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: CareBeaconRadii.inputBorder,
          borderSide: const BorderSide(color: CareBeaconColors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: CareBeaconRadii.inputBorder,
          borderSide: const BorderSide(color: CareBeaconColors.pine, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: CareBeaconRadii.inputBorder,
          borderSide: const BorderSide(color: CareBeaconColors.highRisk, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: CareBeaconRadii.inputBorder,
          borderSide: const BorderSide(color: CareBeaconColors.highRisk, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CareBeaconColors.surface,
        indicatorColor: CareBeaconColors.pineSoft,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? CareBeaconColors.pine : CareBeaconColors.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? CareBeaconColors.pine : CareBeaconColors.inkMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CareBeaconColors.inkPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: CareBeaconRadii.inputBorder),
      ),
      dividerTheme: const DividerThemeData(
        color: CareBeaconColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
