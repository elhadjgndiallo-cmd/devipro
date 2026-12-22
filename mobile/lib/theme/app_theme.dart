import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens — recopiés EXACTEMENT depuis le prototype HTML
/// (devi_pro_prototype.html : variables CSS `:root`).
class AppColors {
  AppColors._();

  static const bg = Color(0xFFF6F2E9); // fond général (papier clair)
  static const paper = Color(0xFFFDFBF6); // cartes / surfaces
  static const ink = Color(0xFF1B1A17); // texte principal
  static const inkSoft = Color(0xFF6B6459); // texte secondaire

  static const navy = Color(0xFF1B2A4A); // couleur de marque principale
  static const navyLight = Color(0xFF2E4368);

  static const gold = Color(0xFFC68A1F); // accent / actions positives
  static const goldLight = Color(0xFFF0C862);

  static const green = Color(0xFF3F7D58); // succès / payé
  static const terracotta = Color(0xFFC1502E); // alerte / refus / admin

  static const line = Color(0xFFE1D9C6); // séparateurs
}

/// Polices — mêmes familles que la maquette :
/// Fraunces (titres), Inter (corps), IBM Plex Mono (montants / références).
class AppFonts {
  AppFonts._();

  static TextStyle display({
    double size = 20,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
  }) =>
      GoogleFonts.fraunces(fontSize: size, fontWeight: weight, color: color);

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
  }) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color);

  static TextStyle mono({
    double size = 11,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.inkSoft,
  }) =>
      GoogleFonts.ibmPlexMono(fontSize: size, fontWeight: weight, color: color);
}

class AppRadius {
  AppRadius._();
  static const sm = 10.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const pill = 100.0;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.navy,
        secondary: AppColors.gold,
        surface: AppColors.paper,
        error: AppColors.terracotta,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppFonts.display(size: 20, color: AppColors.ink),
        iconTheme: const IconThemeData(color: AppColors.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.line, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.gold, width: 2),
        ),
        labelStyle: AppFonts.mono(size: 10.5, color: AppColors.inkSoft),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.paper,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          textStyle: AppFonts.body(size: 14.5, weight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.navy, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          textStyle: AppFonts.body(size: 14.5, weight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1),
    );
  }
}

Color colorFromHex(String hex, {Color fallback = AppColors.navy}) {
  var h = hex.trim().replaceAll('#', '');
  if (h.length == 6) h = 'FF$h';
  if (h.length != 8) return fallback;
  final n = int.tryParse(h, radix: 16);
  return n == null ? fallback : Color(n);
}

String colorToHex(Color color) {
  // ignore: deprecated_member_use
  final v = color.value.toRadixString(16).padLeft(8, '0');
  return '#${v.substring(2).toUpperCase()}';
}
