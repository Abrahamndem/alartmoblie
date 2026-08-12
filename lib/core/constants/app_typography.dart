import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography definitions using Inter font family.
class AppTypography {
  AppTypography._();

  static TextStyle _inter({
    required double size,
    required FontWeight weight,
    required Color color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ─── Headlines ───
  static TextStyle headline1(Color color) =>
      _inter(size: 28, weight: FontWeight.w700, color: color, height: 1.3);
  static TextStyle headline2(Color color) =>
      _inter(size: 22, weight: FontWeight.w600, color: color, height: 1.3);
  static TextStyle headline3(Color color) =>
      _inter(size: 18, weight: FontWeight.w600, color: color, height: 1.4);

  // ─── Body ───
  static TextStyle bodyLarge(Color color) =>
      _inter(size: 16, weight: FontWeight.w400, color: color, height: 1.5);
  static TextStyle bodyMedium(Color color) =>
      _inter(size: 14, weight: FontWeight.w400, color: color, height: 1.5);
  static TextStyle bodySmall(Color color) =>
      _inter(size: 12, weight: FontWeight.w400, color: color, height: 1.5);

  // ─── Labels ───
  static TextStyle labelLarge(Color color) => _inter(
      size: 14,
      weight: FontWeight.w600,
      color: color,
      height: 1.4,
      letterSpacing: 0.5);
  static TextStyle labelMedium(Color color) => _inter(
      size: 12,
      weight: FontWeight.w500,
      color: color,
      height: 1.4,
      letterSpacing: 0.3);
  static TextStyle labelSmall(Color color) => _inter(
      size: 10,
      weight: FontWeight.w500,
      color: color,
      height: 1.4,
      letterSpacing: 0.3);

  // ─── Numbers (for prices/scores) ───
  static TextStyle number(Color color) => _inter(
      size: 16,
      weight: FontWeight.w600,
      color: color,
      height: 1.2,
      letterSpacing: -0.2);
  static TextStyle numberLarge(Color color) => _inter(
      size: 24,
      weight: FontWeight.w700,
      color: color,
      height: 1.2,
      letterSpacing: -0.3);
}
