import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Colors ────────────────────────────────────────────────────────────
  static const Color primary        = Color(0xFF3B6D11);
  static const Color primaryDark    = Color(0xFF2C5F2D);
  static const Color primaryMedium  = Color(0xFF639922);
  static const Color primaryLight   = Color(0xFF97C459);
  static const Color primarySurface = Color(0xFFEAF3DE);
  static const Color textDark       = Color(0xFF1D2B1A);
  static const Color textMuted      = Color(0xFF6B7C69);
  static const Color danger         = Color(0xFFE24B4A);
  static const Color amber          = Color(0xFFE67E22);
  static const Color background     = Color(0xFFF8FBF5);
  static const Color cardBg         = Colors.white;
  static const Color divider        = Color(0xFFE8EDE6);

  // ── Text styles ───────────────────────────────────────────────────────
  static const TextStyle displayLg = TextStyle(
    fontFamily: 'Inter', fontSize: 28, fontWeight: FontWeight.w700,
    color: textDark, letterSpacing: -0.5,
  );
  static const TextStyle displayMd = TextStyle(
    fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w700,
    color: textDark,
  );
  static const TextStyle titleLg = TextStyle(
    fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w700,
    color: textDark,
  );
  static const TextStyle titleMd = TextStyle(
    fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w600,
    color: textDark,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w400,
    color: textDark, height: 1.5,
  );
  static const TextStyle bodySm = TextStyle(
    fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w400,
    color: textMuted,
  );
  static const TextStyle labelMd = TextStyle(
    fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w500,
    color: textDark,
  );

  // ── Theme data ────────────────────────────────────────────────────────
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: background,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cardBg,
        foregroundColor: textDark,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter', fontSize: 17, fontWeight: FontWeight.w700,
          color: textDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          textStyle: const TextStyle(
            fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          textStyle: const TextStyle(
            fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: primarySurface.withOpacity(0.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(fontFamily: 'Inter', color: textMuted, fontSize: 14),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: divider, width: 0.8),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardBg,
        selectedItemColor: primary,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontFamily: 'Inter', fontSize: 11),
      ),
    );
  }
}
