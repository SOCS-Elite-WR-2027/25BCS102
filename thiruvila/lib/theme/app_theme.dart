import 'package:flutter/material.dart';

/// Traditional South Indian festival palette: Maroon, Gold, Cream & Marigold Orange.
class ThiruvilaColors {
  ThiruvilaColors._();

  // Brand Core
  static const Color maroon = Color(0xFF6D1A2B);
  static const Color maroonDeep = Color(0xFF4A0F1C);
  static const Color maroonLight = Color(0xFF91283F);

  static const Color gold = Color(0xFFD4A017);
  static const Color goldBright = Color(0xFFF2C94C);
  static const Color goldSoft = Color(0xFFFBF0CE);
  static const Color goldDark = Color(0xFF9C720A);

  static const Color orange = Color(0xFFE66A1F);
  static const Color orangeSoft = Color(0xFFFCE7D8);
  static const Color saffron = Color(0xFFF28C28);

  // Light Surfaces
  static const Color cream = Color(0xFFFFF8EE);
  static const Color ivory = Color(0xFFFFFDF9);
  static const Color sandalwood = Color(0xFFF6E9D5);
  static const Color borderLight = Color(0xFFE8D5B8);

  // Text
  static const Color ink = Color(0xFF2B1810);
  static const Color inkMuted = Color(0xFF6D4F42);
  static const Color inkFaint = Color(0xFF9C7E70);

  // Semantic
  static const Color leafGreen = Color(0xFF2E7D32);
  static const Color leafGreenSoft = Color(0xFFE4F4E5);
  static const Color teal = Color(0xFF0E6B6B);
  static const Color tealSoft = Color(0xFFDFF1F1);
  static const Color crimson = Color(0xFFB71C1C);
  static const Color crimsonSoft = Color(0xFFFBE6E6);

  // Dark Surfaces
  static const Color darkBg = Color(0xFF180C10);
  static const Color darkSurface = Color(0xFF251419);
  static const Color darkCard = Color(0xFF2F1920);
  static const Color darkBorder = Color(0xFF4B2B34);
  static const Color darkText = Color(0xFFFFF3E0);
  static const Color darkTextMuted = Color(0xFFD9BCA8);

  // Chart Palette (traditional silk tones)
  static const List<Color> chartPalette = [
    maroon,
    orange,
    gold,
    teal,
    leafGreen,
    Color(0xFF8E44AD),
    Color(0xFFD84315),
  ];

  // Avatar Palette for family members
  static const List<Color> avatarPalette = [
    Color(0xFF6D1A2B),
    Color(0xFFE66A1F),
    Color(0xFF0E6B6B),
    Color(0xFFB8860B),
    Color(0xFF2E7D32),
    Color(0xFF7B3F61),
    Color(0xFFC04A2A),
    Color(0xFF3E5F8A),
  ];

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4A0F1C),
      Color(0xFF751D2F),
      Color(0xFF9A2F26),
    ],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF4CE5B),
      Color(0xFFD4A017),
      Color(0xFFB8810A),
    ],
  );

  static const LinearGradient marigoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF28C28),
      Color(0xFFD9581A),
    ],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: ThiruvilaColors.maroon,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFF7DDE2),
      onPrimaryContainer: ThiruvilaColors.maroonDeep,
      secondary: ThiruvilaColors.orange,
      onSecondary: Colors.white,
      secondaryContainer: ThiruvilaColors.orangeSoft,
      onSecondaryContainer: Color(0xFF5D2607),
      tertiary: ThiruvilaColors.gold,
      onTertiary: ThiruvilaColors.ink,
      tertiaryContainer: ThiruvilaColors.goldSoft,
      onTertiaryContainer: Color(0xFF4F3803),
      error: ThiruvilaColors.crimson,
      onError: Colors.white,
      errorContainer: ThiruvilaColors.crimsonSoft,
      onErrorContainer: Color(0xFF6A0F0F),
      surface: ThiruvilaColors.ivory,
      onSurface: ThiruvilaColors.ink,
      surfaceContainerHighest: ThiruvilaColors.sandalwood,
      onSurfaceVariant: ThiruvilaColors.inkMuted,
      outline: ThiruvilaColors.borderLight,
      outlineVariant: Color(0xFFF0E1CA),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ThiruvilaColors.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: ThiruvilaColors.maroon,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: ThiruvilaColors.ivory,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: ThiruvilaColors.borderLight, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ThiruvilaColors.ivory,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.maroon, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.crimson),
        ),
        labelStyle: const TextStyle(color: ThiruvilaColors.inkMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ThiruvilaColors.maroon,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ThiruvilaColors.maroon,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ThiruvilaColors.maroon,
          side: const BorderSide(color: ThiruvilaColors.maroon, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ThiruvilaColors.orange,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ThiruvilaColors.sandalwood.withValues(alpha: 0.65),
        selectedColor: ThiruvilaColors.maroon,
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: ThiruvilaColors.ink,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: ThiruvilaColors.borderLight),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ThiruvilaColors.ivory,
        indicatorColor: ThiruvilaColors.goldSoft,
        elevation: 4,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: ThiruvilaColors.maroon,
            );
          }
          return const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: ThiruvilaColors.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: ThiruvilaColors.maroon, size: 24);
          }
          return const IconThemeData(color: ThiruvilaColors.inkMuted, size: 22);
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: ThiruvilaColors.maroonDeep,
        indicatorColor: ThiruvilaColors.gold,
        selectedIconTheme: IconThemeData(color: ThiruvilaColors.maroonDeep),
        unselectedIconTheme: IconThemeData(color: Color(0xFFE7C8B5)),
        selectedLabelTextStyle: TextStyle(
          color: ThiruvilaColors.goldBright,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: Color(0xFFE7C8B5),
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ThiruvilaColors.maroonDeep,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: ThiruvilaColors.borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: ThiruvilaColors.goldBright,
      onPrimary: ThiruvilaColors.maroonDeep,
      primaryContainer: ThiruvilaColors.maroon,
      onPrimaryContainer: ThiruvilaColors.goldSoft,
      secondary: ThiruvilaColors.saffron,
      onSecondary: ThiruvilaColors.maroonDeep,
      secondaryContainer: Color(0xFF5A2A12),
      onSecondaryContainer: ThiruvilaColors.orangeSoft,
      tertiary: ThiruvilaColors.gold,
      onTertiary: ThiruvilaColors.ink,
      tertiaryContainer: Color(0xFF4A380C),
      onTertiaryContainer: ThiruvilaColors.goldSoft,
      error: Color(0xFFEF9A9A),
      onError: Color(0xFF4A0A0A),
      errorContainer: Color(0xFF5B1B1B),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: ThiruvilaColors.darkSurface,
      onSurface: ThiruvilaColors.darkText,
      surfaceContainerHighest: ThiruvilaColors.darkCard,
      onSurfaceVariant: ThiruvilaColors.darkTextMuted,
      outline: ThiruvilaColors.darkBorder,
      outlineVariant: Color(0xFF3A2027),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ThiruvilaColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: ThiruvilaColors.darkSurface,
        foregroundColor: ThiruvilaColors.goldBright,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ThiruvilaColors.goldBright,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: ThiruvilaColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: ThiruvilaColors.darkBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ThiruvilaColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF211116),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ThiruvilaColors.goldBright, width: 1.6),
        ),
        labelStyle: const TextStyle(color: ThiruvilaColors.darkTextMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ThiruvilaColors.goldBright,
          foregroundColor: ThiruvilaColors.maroonDeep,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ThiruvilaColors.goldBright,
          foregroundColor: ThiruvilaColors.maroonDeep,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ThiruvilaColors.goldBright,
          side: const BorderSide(color: ThiruvilaColors.goldBright, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ThiruvilaColors.saffron,
        foregroundColor: ThiruvilaColors.maroonDeep,
        elevation: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ThiruvilaColors.darkSurface,
        indicatorColor: ThiruvilaColors.maroon,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: ThiruvilaColors.goldBright,
            );
          }
          return const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: ThiruvilaColors.darkTextMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: ThiruvilaColors.goldBright, size: 24);
          }
          return const IconThemeData(color: ThiruvilaColors.darkTextMuted, size: 22);
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Color(0xFF13080B),
        indicatorColor: ThiruvilaColors.goldBright,
        selectedIconTheme: IconThemeData(color: ThiruvilaColors.maroonDeep),
        unselectedIconTheme: IconThemeData(color: ThiruvilaColors.darkTextMuted),
        selectedLabelTextStyle: TextStyle(
          color: ThiruvilaColors.goldBright,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: ThiruvilaColors.darkTextMuted,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ThiruvilaColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
