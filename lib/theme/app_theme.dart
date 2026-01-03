import 'package:flutter/material.dart';

/// Elegant iOS-style color palette - subtle and refined
class AppColors {
  // Backgrounds
  static const Color background = Color(0xFFF2F2F7); // iOS system gray 6
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  
  // Text colors
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary = Color(0xFFC7C7CC);
  
  // Subtle accent colors
  static const Color accent = Color(0xFF007AFF); // iOS blue
  static const Color accentLight = Color(0xFF5AC8FA); // iOS light blue
  static const Color success = Color(0xFF34C759); // iOS green
  static const Color warning = Color(0xFFFF9500); // iOS orange
  static const Color danger = Color(0xFFFF3B30); // iOS red
  
  // Divider & borders
  static const Color divider = Color(0xFFE5E5EA);
  static const Color border = Color(0xFFD1D1D6);
}

/// Elegant gradients - soft and refined
class AppGradients {
  static const List<Color> high = [Color(0xFF5AC8FA), Color(0xFF007AFF)]; // Light blue → blue
  static const List<Color> mid = [Color(0xFFFFD60A), Color(0xFFFF9500)]; // Yellow → orange
  static const List<Color> low = [Color(0xFFFF6B6B), Color(0xFFFF3B30)]; // Coral → red
  static const List<Color> neutral = [Color(0xFFE5E5EA), Color(0xFFC7C7CC)]; // Gray gradient
}

/// Elegant SF-style typography
class AppTextStyles {
  static const String primaryFontFamily = '.SF Pro Text';

  static TextStyle get largeTitle => const TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.37,
      );

  static TextStyle get headline => const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.35,
      );

  static TextStyle get title => const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.41,
      );

  static TextStyle get body => const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.4,
        letterSpacing: -0.41,
      );

  static TextStyle get callout => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.35,
        letterSpacing: -0.32,
      );

  static TextStyle get caption => const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        letterSpacing: 0,
      );
}

/// Light iOS-style ThemeData
class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.accentLight,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
        titleTextStyle: AppTextStyles.headline.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 0.5,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.largeTitle.copyWith(color: AppColors.textPrimary),
        headlineMedium: AppTextStyles.headline.copyWith(color: AppColors.textPrimary),
        titleMedium: AppTextStyles.title.copyWith(color: AppColors.textPrimary),
        bodyMedium: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
        bodySmall: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
