import 'package:flutter/material.dart';

/// KampusTrade v3.0 60-30-10 Design Tokens (Coastal Lagoon & Sunlit Marigold).
/// All neutral shades share the same 185 deg seafoam-pearl hue.
// AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
class AppColors {
  // 60% Main Color: Seafoam-Pearl canvas & pure card surfaces (Light)
  static const Color scaffoldBg = Color(0xFFF4FAFA);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFE6F3F4);
  static const Color borderSubtle = Color(0xFFCDE3E5);

  // 30% Secondary Brand Color: Fresh Lagoon Teal & Deep Lagoon Ink (Light)
  static const Color lagoonTeal = Color(0xFF10828C); // 4.57:1 w/ #FFFFFF (AA)
  static const Color deepLagoonTeal = Color(0xFF0E7C86); // 4.95:1 on white (AA)
  static const Color serviceTeal = Color(0xFF2A6F77); // 5.71:1 w/ #FFFFFF (AA)
  static const Color lagoonWash = Color(0xFFD9F1F3);
  static const Color textPrimary = Color(0xFF0F2F33); // 13.49:1 on #F4FAFA
  static const Color textMuted = Color(0xFF46686D); // 5.75:1 on #F4FAFA (AA)

  // 10% Loud Pop Accent: Sunlit Marigold paired with Deep Lagoon Ink (AA+)
  static const Color popMarigold = Color(0xFFF4A226);
  static const Color popMarigoldText = Color(0xFF0F2F33); // 6.81:1 on #F4A226
  static const Color popMarigoldSoft = Color(0xFFFEF4E2);
  static const Color popMarigoldShadow = Color(0xFFD47E08);

  // 10% Loud Pop Accent (Dark Mode)
  static const Color popMarigoldDark = Color(0xFFF6AD2B);
  static const Color popMarigoldDarkText = Color(0xFF0B1B1E); // 9.19:1 AAA

  // Semantic Status Tokens (always paired with icon + word)
  static const Color successGreen = Color(0xFF0F7B4F); // 5.29:1 w/ white
  static const Color warningAmber = Color(0xFFB45309); // 5.02:1 w/ white
  static const Color dangerRed = Color(0xFFB91C1C); // 6.47:1 w/ white
  static const Color dangerRedOnDark = Color(0xFFFF7A7A); // 6.95:1 on #0B1B1E

  // 60% Main Color (Dark Mode, same 185 deg seafoam-teal hue)
  static const Color darkBg = Color(0xFF0B1B1E);
  static const Color darkSurface = Color(0xFF13282C);
  static const Color darkSurfaceSubtle = Color(0xFF1B353A);
  static const Color darkBorder = Color(0xFF26464D);
  static const Color darkTextPrimary = Color(0xFFEDF6F7); // 16.08:1 on #0B1B1E
  static const Color darkTextMuted = Color(0xFF94B6BA); // 7.06:1 on #13282C
  static const Color darkBrandTint = Color(0xFF38BEC9); // 6.86:1 on #13282C

  /// Helper getters for theme-aware tokens
  static Color popColor(bool isDark) =>
      isDark ? popMarigoldDark : popMarigold;

  static Color popForeground(bool isDark) =>
      isDark ? popMarigoldDarkText : popMarigoldText;

  static Color priceColor(bool isDark) =>
      isDark ? darkBrandTint : deepLagoonTeal;

  static Color destructiveColor(bool isDark) =>
      isDark ? dangerRedOnDark : dangerRed;

  /// Tabular figures + slashed zero for RM prices, Matric IDs, and SDG stats.
  static const List<FontFeature> numericFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
    FontFeature.slashedZero(),
  ];

  /// Warm sunlit-marigold shadow for the loud 10% pop controls.
  static List<BoxShadow> popShadow({bool isDark = false}) => [
        BoxShadow(
          color: (isDark ? popMarigoldDark : popMarigoldShadow)
              .withValues(alpha: isDark ? 0.38 : 0.34),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: popMarigold.withValues(alpha: isDark ? 0.20 : 0.16),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  /// Soft lagoon-tinted elevation shadow for the floating bottom dock.
  static List<BoxShadow> dockShadow({bool isDark = false}) => [
        BoxShadow(
          color: (isDark ? Colors.black : textPrimary)
              .withValues(alpha: isDark ? 0.50 : 0.08),
          blurRadius: 24,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
      ];
}

// AI-assisted: Google Stitch & Google Antigravity, see AI Log #5
class AppTheme {
  static TextTheme _buildTextTheme(Color primary, Color muted) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: primary,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: primary,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primary,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: primary,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primary,
        height: 1.45,
      ),
      // Never thin strokes on small text (minimum w500).
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: muted,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: AppColors.lagoonTeal,
      onPrimary: Colors.white,
      primaryContainer: AppColors.lagoonWash,
      onPrimaryContainer: AppColors.textPrimary,
      secondary: AppColors.popMarigold,
      onSecondary: AppColors.popMarigoldText,
      secondaryContainer: AppColors.popMarigoldSoft,
      onSecondaryContainer: AppColors.textPrimary,
      surface: AppColors.surfaceWhite,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textMuted,
      surfaceContainerHighest: AppColors.surfaceSubtle,
      outline: AppColors.borderSubtle,
      outlineVariant: AppColors.borderSubtle,
      error: AppColors.dangerRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
      textTheme: _buildTextTheme(AppColors.textPrimary, AppColors.textMuted),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.scaffoldBg,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      // 10% Loud Pop Sunlit Marigold + Deep Lagoon Ink on primary CTAs (6.81:1)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.popMarigold,
          foregroundColor: AppColors.popMarigoldText,
          disabledBackgroundColor: AppColors.borderSubtle,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      // 30% Secondary Fresh Lagoon Teal on outlined secondary CTAs
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepLagoonTeal,
          side: const BorderSide(color: AppColors.lagoonTeal, width: 1.5),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepLagoonTeal,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceWhite,
        selectedColor: AppColors.lagoonTeal,
        side: const BorderSide(color: AppColors.borderSubtle),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.lagoonTeal;
            }
            return AppColors.surfaceWhite;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return AppColors.textPrimary;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.borderSubtle),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceSubtle,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textMuted,
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lagoonTeal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dangerRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dangerRed, width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.darkBrandTint,
      onPrimary: AppColors.darkBg,
      primaryContainer: AppColors.darkSurfaceSubtle,
      onPrimaryContainer: AppColors.darkTextPrimary,
      secondary: AppColors.popMarigoldDark,
      onSecondary: AppColors.popMarigoldDarkText,
      secondaryContainer: Color(0xFF3E2D12),
      onSecondaryContainer: Color(0xFFFFE5B4),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      onSurfaceVariant: AppColors.darkTextMuted,
      surfaceContainerHighest: AppColors.darkSurfaceSubtle,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
      error: AppColors.dangerRedOnDark,
      onError: AppColors.darkBg,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      textTheme: _buildTextTheme(
        AppColors.darkTextPrimary,
        AppColors.darkTextMuted,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.popMarigoldDark,
          foregroundColor: AppColors.popMarigoldDarkText,
          disabledBackgroundColor: AppColors.darkSurfaceSubtle,
          disabledForegroundColor: AppColors.darkTextMuted,
          elevation: 0,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkBrandTint,
          side: const BorderSide(color: AppColors.darkBrandTint, width: 1.5),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.darkBrandTint,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedColor: AppColors.darkBrandTint,
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.darkTextPrimary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.darkBg,
        ),
        checkmarkColor: AppColors.darkBg,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.darkBrandTint;
            }
            return AppColors.darkSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.darkBg;
            }
            return AppColors.darkTextPrimary;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.darkBorder),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceSubtle,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(
          color: AppColors.darkTextMuted,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(
          color: AppColors.darkTextMuted,
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.darkBrandTint, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.dangerRedOnDark, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppColors.darkSurfaceSubtle,
        contentTextStyle: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
