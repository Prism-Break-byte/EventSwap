import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Barve po oblikovanju EventSwap (Tailwind paleta: gray, blue, emerald).
/// Imena ostanejo ista, zato ostali zasloni delujejo brez sprememb.
abstract final class AppColors {
  static const bg = Color(0xFFF8FAFC); // slate-50, ozadje
  static const surface = Color(0xFFFFFFFF); // kartice in polja
  static const border = Color(0xFFE5E7EB); // gray-200
  static const line = Color(0xFFD1D5DB); // gray-300, obrobe polj
  static const ink = Color(0xFF111827); // gray-900
  static const muted = Color(0xFF6B7280); // gray-500
  static const soft = Color(0xFF374151); // gray-700
  static const accent = Color(0xFFEFF6FF); // blue-50, značke
  static const accentText = Color(0xFF1D4ED8); // blue-700
  static const stub = Color(0xFF1D4ED8); // blue-700, logotip in glava
  static const sold = Color(0xFFD1D5DB); // gray-300
  static const soldStub = Color(0xFFE5E7EB); // gray-200
  static const imageBg = Color(0xFFE2E8F0); // slate-200
  static const green = Color(0xFF047857); // emerald-700
  static const greenSoft = Color(0xFFECFDF5); // emerald-50
  static const danger = Color(0xFFDC2626); // red-600
}

/// Pisava Inter (font-sans). Ime funkcije je ohranjeno zaradi združljivosti.
TextStyle manrope({
  double size = 15,
  FontWeight weight = FontWeight.w500,
  Color color = AppColors.ink,
  double letterSpacing = 0,
}) =>
    GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color, letterSpacing: letterSpacing);

InputDecoration fieldDecoration({
  String? hint,
  IconData? icon,
  Widget? suffix,
  Color fill = AppColors.surface,
  Color border = AppColors.line,
}) {
  final side = BorderSide(color: border);
  final radius = BorderRadius.circular(12);
  return InputDecoration(
    hintText: hint,
    hintStyle: manrope(color: AppColors.muted),
    prefixIcon: icon == null ? null : Icon(icon, color: AppColors.muted, size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: fill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(borderRadius: radius, borderSide: side),
    enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: side),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: AppColors.accentText, width: 1.5),
    ),
  );
}

ThemeData buildAppTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.light(
        primary: AppColors.stub,
        secondary: AppColors.accentText,
        surface: AppColors.surface,
      ),
    );
