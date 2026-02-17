import 'package:flutter/material.dart';

/// Semantic color tokens for the todo app.
/// Based on productivity tool color palette best practices.
abstract final class AppColors {
  // Brand / Primary
  static const primary = Color(0xFF3B82F6);
  static const primaryLight = Color(0xFF60A5FA);
  static const primaryDark = Color(0xFF2563EB);

  // Call-to-Action
  static const cta = Color(0xFFF97316);
  static const ctaLight = Color(0xFFFB923C);

  // Semantic Status
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);

  // Light Mode Neutrals
  static const backgroundLight = Color(0xFFF8FAFC);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const textLight = Color(0xFF1E293B);
  static const textMutedLight = Color(0xFF64748B);
  static const borderLight = Color(0xFFE2E8F0);

  // Dark Mode Neutrals - OLED optimized minimalist
  static const backgroundDark = Color(0xFF000000); // True black for OLED
  static const surfaceDark = Color(0xFF0A0E27); // Midnight blue, subtle
  static const surfaceVariantDark = Color(0xFF121212); // Elevated surfaces
  static const textDark = Color(0xFFF1F5F9); // High contrast
  static const textMutedDark = Color(0xFF94A3B8); // Readable muted
  static const borderDark = Color(0xFF1E293B); // Subtle borders

  // Priority Colors - semantic mapping handled in AppThemeExtension
  static const priorityLow = Color(0xFF22C55E);
  static const priorityMedium = Color(0xFFF59E0B);
  static const priorityHigh = Color(0xFFEF4444);
}