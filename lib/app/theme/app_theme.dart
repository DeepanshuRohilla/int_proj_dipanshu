import 'package:flutter/material.dart';

/// Slack-inspired color palette and Material 3 theme configuration.
class AppColors {
  AppColors._();

  // Brand & sidebar colors (Slack aubergine inspired)
  static const Color aubergine = Color(0xFF3F0E40);
  static const Color aubergineDark = Color(0xFF350D36);
  static const Color activeChannel = Color(0xFF1164A3);
  static const Color sidebarHover = Color(0xFF522653);
  static const Color sidebarText = Color(0xFFCFC3CF);
  static const Color sidebarTextBright = Color(0xFFFFFFFF);
  static const Color sidebarDivider = Color(0xFF522653);

  // Presence & badges
  static const Color onlineGreen = Color(0xFF2BAC76);
  static const Color awayAmber = Color(0xFFECB22E);
  static const Color offlineGrey = Color(0xFF8C8C8C);
  static const Color unreadBadge = Color(0xFFE01E5A);

  // Light chat surface
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF8F8F8);
  static const Color border = Color(0xFFDDDDDD);
  static const Color textPrimary = Color(0xFF1D1C1D);
  static const Color textSecondary = Color(0xFF616061);
  static const Color searchHighlight = Color(0xFFFFE082);
  static const Color ownMessageBg = Color(0xFFF3F8FC);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.aubergine,
      primary: AppColors.aubergine,
      secondary: AppColors.activeChannel,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: AppColors.border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.activeChannel, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.unreadBadge),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.aubergine,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
