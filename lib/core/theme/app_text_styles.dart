import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle _inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Display ────────────────────────────────────────
  static TextStyle displayLarge(BuildContext context) => _inter(
        57, weight: FontWeight.w700, height: 1.12, letterSpacing: -0.5,
        color: _textColor(context),
      );

  static TextStyle displayMedium(BuildContext context) => _inter(
        45, weight: FontWeight.w700, height: 1.16,
        color: _textColor(context),
      );

  // ── Headline ───────────────────────────────────────
  static TextStyle headlineLarge(BuildContext context) => _inter(
        32, weight: FontWeight.w700, height: 1.25,
        color: _textColor(context),
      );

  static TextStyle headlineMedium(BuildContext context) => _inter(
        28, weight: FontWeight.w600, height: 1.29,
        color: _textColor(context),
      );

  static TextStyle headlineSmall(BuildContext context) => _inter(
        24, weight: FontWeight.w600, height: 1.33,
        color: _textColor(context),
      );

  // ── Title ──────────────────────────────────────────
  static TextStyle titleLarge(BuildContext context) => _inter(
        22, weight: FontWeight.w600, height: 1.27,
        color: _textColor(context),
      );

  static TextStyle titleMedium(BuildContext context) => _inter(
        16, weight: FontWeight.w600, height: 1.5, letterSpacing: 0.15,
        color: _textColor(context),
      );

  static TextStyle titleSmall(BuildContext context) => _inter(
        14, weight: FontWeight.w600, height: 1.43, letterSpacing: 0.1,
        color: _textColor(context),
      );

  // ── Body ───────────────────────────────────────────
  static TextStyle bodyLarge(BuildContext context) => _inter(
        16, weight: FontWeight.w400, height: 1.5, letterSpacing: 0.5,
        color: _textColor(context),
      );

  static TextStyle bodyMedium(BuildContext context) => _inter(
        14, weight: FontWeight.w400, height: 1.43, letterSpacing: 0.25,
        color: _textColor(context),
      );

  static TextStyle bodySmall(BuildContext context) => _inter(
        12, weight: FontWeight.w400, height: 1.33, letterSpacing: 0.4,
        color: _secondaryColor(context),
      );

  // ── Label ──────────────────────────────────────────
  static TextStyle labelLarge(BuildContext context) => _inter(
        14, weight: FontWeight.w500, height: 1.43, letterSpacing: 0.1,
        color: _textColor(context),
      );

  static TextStyle labelMedium(BuildContext context) => _inter(
        12, weight: FontWeight.w500, height: 1.33, letterSpacing: 0.5,
        color: _textColor(context),
      );

  static TextStyle labelSmall(BuildContext context) => _inter(
        11, weight: FontWeight.w500, height: 1.45, letterSpacing: 0.5,
        color: _secondaryColor(context),
      );

  // ── Helpers ────────────────────────────────────────
  static Color _textColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  }

  static Color _secondaryColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  }

  // ── Static (no context) ───────────────────────────
  static TextStyle get moneyStyle => _inter(
        24, weight: FontWeight.w700, color: AppColors.primary,
      );

  static TextStyle get chipLabel => _inter(
        11, weight: FontWeight.w600, letterSpacing: 0.4,
      );
}
