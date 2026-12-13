import 'package:flutter/material.dart';

/// MaternalCare application theme — rose/pink palette for maternal health aesthetic
class AppTheme {
  AppTheme._();

  // Brand palette — matching android.html / monitoring.html template
  static const Color primaryColor = Color(0xFF0D9488); // teal-600
  static const Color primaryHover = Color(0xFF0F766E); // teal-700
  static const Color primarySoft = Color(0xFFF0FDFA); // teal-50
  static const Color primaryBorder = Color(0xFFCCFBF1); // teal-100
  static const Color primaryLight = Color(0xCCCCFBF1);
  static const Color accentColor = Color(0xFFFFB25C); // amber warning
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E293B); // slate-800
  static const Color textPrimary = Color(0xFF0F172A); // slate-900
  static const Color textSecondary = Color(0xFF475569); // slate-600

  // Semantic surfaces
  static const Color bg = Color(0xFFF8FAFC); // slate-50
  static const Color border = Color(0xFFE2E8F0); // slate-200
  static const Color borderSoft = Color(0xFFF1F5F9); // slate-100
  static const Color muted = Color(0xFF64748B); // slate-500
  static const Color mutedLight = Color(0xFF94A3B8); // slate-400

  // Triase (Merah / Kuning / Hijau)
  static const Color dangerColor = Color(0xFFDC2626); // rose-600
  static const Color dangerBg = Color(0xFFFFF1F2); // rose-50
  static const Color dangerBorder = Color(0xFFFECDD3);
  static const Color warnColor = Color(0xFFD97706); // amber-600
  static const Color warnBg = Color(0xFFFFFBEB); // amber-50
  static const Color warnBorder = Color(0xFFFDE68A);
  static const Color okColor = Color(0xFF059669); // emerald-600
  static const Color okBg = Color(0xFFECFDF5); // emerald-50
  static const Color okBorder = Color(0xFFA7F3D0);

  // Light theme
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),
        // android.html never greys a control on press — it answers with a
        // colour shift or a small scale. Material's defaults are a translucent
        // grey highlight (0x66BCBCBC) and a grey ripple, which read as a stray
        // "tap effect" on every InkWell. Both are switched off here so no
        // surface in the app flashes grey.
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 2,
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          margin: EdgeInsets.zero,
        ),
        // Buttons paint the ink overlay rather than the splash, and that does
        // not consult splashColor — an explicit transparent overlay is the
        // only way to stop them darkening their own fill while pressed.
        // Screens that pass their own styleFrom leave overlayColor unset, so
        // these theme entries still apply to them.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            overlayColor: Colors.transparent,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(overlayColor: Colors.transparent),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(overlayColor: Colors.transparent),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(overlayColor: Colors.transparent),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(overlayColor: Colors.transparent),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.zero,
        ),
      );

  // Dark theme
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.dark,
        ),
        // Same reasoning as the light theme: no grey press flash.
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 2,
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          color: Color(0xFF2A2A3E),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            overlayColor: Colors.transparent,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(overlayColor: Colors.transparent),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(overlayColor: Colors.transparent),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(overlayColor: Colors.transparent),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(overlayColor: Colors.transparent),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF2A2A3E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.zero,
        ),
      );
}
