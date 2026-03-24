import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────
  static const Color primary = Color(0xFF1E1E1E);      // Deep Carbon
  static const Color accent = Color(0xFFC5A059);       // Sand Gold
  static const Color secondary = Color(0xFF334155);    // Slate Blue Grey

  // ── Semantic ───────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // ── Neutral ────────────────────────────────────────
  static const Color grey50  = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey900 = Color(0xFF111827);

  // ── Light Surface (Royal Minimalist) ───────────────
  static const Color lightBackground = Color(0xFFFCFBF7); // Warm Ivory
  static const Color lightSurface    = Color(0xFFFFFFFF);
  static const Color lightCard       = Color(0xFFFFFFFF);
  static const Color lightDivider    = Color(0xFFE5E2D0);

  // ── Dark Surface (Pure Noir) ───────────────────────
  static const Color darkBackground = Color(0xFF000000); // Absolute Black
  static const Color darkSurface    = Color(0xFF0A0A0A);
  static const Color darkCard       = Color(0xFF121212);
  static const Color darkDivider    = Color(0xFF222222);

  // ── Text ───────────────────────────────────────────
  static const Color textPrimaryLight   = Color(0xFF0A192F); // Deep Navy
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textPrimaryDark    = Color(0xFFFFFFFF); // Pure White
  static const Color textSecondaryDark  = Color(0xFFBBBBBB);

  // ── Category Colors ────────────────────────────────
  static const Color catCard        = Color(0xFF1E1E1E);
  static const Color catText        = Color(0xFFFFFFFF);

  // ── Flat Styles (Replaced Gradients) ──────────────
  // We avoid LinearGradients as requested by the user.
  // Using solid colors instead.
}
