import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Custom theme extension for todo-specific properties.
/// Access via: `Theme.of(context).extension<AppThemeExtension>()!`
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color priorityLow;
  final Color priorityMedium;
  final Color priorityHigh;
  final Color completedOverlay;
  final Color dismissBackground;

  const AppThemeExtension({
    required this.priorityLow,
    required this.priorityMedium,
    required this.priorityHigh,
    required this.completedOverlay,
    required this.dismissBackground,
  });

  static const light = AppThemeExtension(
    priorityLow: AppColors.priorityLow,
    priorityMedium: AppColors.priorityMedium,
    priorityHigh: AppColors.priorityHigh,
    completedOverlay: Color(0x1A64748B),
    dismissBackground: AppColors.error,
  );

  static const dark = AppThemeExtension(
    priorityLow: Color(0xFF4ADE80),
    priorityMedium: Color(0xFFFBBF24),
    priorityHigh: Color(0xFFF87171),
    completedOverlay: Color(0x33475569),
    dismissBackground: Color(0xFFDC2626),
  );

  /// Returns the color for a given priority level (1=low, 2=medium, 3=high).
  Color colorForPriority(int priority) {
    switch (priority) {
      case 3:
        return priorityHigh;
      case 2:
        return priorityMedium;
      default:
        return priorityLow;
    }
  }

  @override
  AppThemeExtension copyWith({
    Color? priorityLow,
    Color? priorityMedium,
    Color? priorityHigh,
    Color? completedOverlay,
    Color? dismissBackground,
  }) {
    return AppThemeExtension(
      priorityLow: priorityLow ?? this.priorityLow,
      priorityMedium: priorityMedium ?? this.priorityMedium,
      priorityHigh: priorityHigh ?? this.priorityHigh,
      completedOverlay: completedOverlay ?? this.completedOverlay,
      dismissBackground: dismissBackground ?? this.dismissBackground,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other == null) return this;
    return AppThemeExtension(
      priorityLow: Color.lerp(priorityLow, other.priorityLow, t)!,
      priorityMedium: Color.lerp(priorityMedium, other.priorityMedium, t)!,
      priorityHigh: Color.lerp(priorityHigh, other.priorityHigh, t)!,
      completedOverlay: Color.lerp(completedOverlay, other.completedOverlay, t)!,
      dismissBackground: Color.lerp(dismissBackground, other.dismissBackground, t)!,
    );
  }
}