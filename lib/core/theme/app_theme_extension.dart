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
  final Color completeSwipeBackground;
  final Color overdueColor;
  final Color dueTodayColor;
  final Color dueSoonColor;

  const AppThemeExtension({
    required this.priorityLow,
    required this.priorityMedium,
    required this.priorityHigh,
    required this.completedOverlay,
    required this.dismissBackground,
    required this.completeSwipeBackground,
    required this.overdueColor,
    required this.dueTodayColor,
    required this.dueSoonColor,
  });

  static const light = AppThemeExtension(
    priorityLow: AppColors.priorityLow,
    priorityMedium: AppColors.priorityMedium,
    priorityHigh: AppColors.priorityHigh,
    completedOverlay: Color(0x1A64748B),
    dismissBackground: AppColors.error,
    completeSwipeBackground: AppColors.success,
    overdueColor: AppColors.error,
    dueTodayColor: AppColors.warning,
    dueSoonColor: Color(0xFFF59E0B),
  );

  static const dark = AppThemeExtension(
    priorityLow: Color(0xFF4ADE80),
    priorityMedium: Color(0xFFFBBF24),
    priorityHigh: Color(0xFFF87171),
    completedOverlay: Color(0x33475569),
    dismissBackground: Color(0xFFDC2626),
    completeSwipeBackground: Color(0xFF16A34A),
    overdueColor: Color(0xFFF87171),
    dueTodayColor: Color(0xFFFBBF24),
    dueSoonColor: Color(0xFFFBBF24),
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

  /// Returns the color for due date urgency (overdue > dueToday > dueSoon).
  Color? colorForDueDate(DateTime? dueDate, bool isCompleted) {
    if (isCompleted || dueDate == null) return null;
    final now = DateTime.now();
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final today = DateTime(now.year, now.month, now.day);
    final threeDaysFromNow = today.add(const Duration(days: 3));

    if (dueDay.isBefore(today)) return overdueColor;
    if (dueDay.isAtSameMomentAs(today)) return dueTodayColor;
    if (dueDay.isAfter(today) && !dueDay.isAfter(threeDaysFromNow)) {
      return dueSoonColor.withValues(alpha: 0.7);
    }
    return null;
  }

  @override
  AppThemeExtension copyWith({
    Color? priorityLow,
    Color? priorityMedium,
    Color? priorityHigh,
    Color? completedOverlay,
    Color? dismissBackground,
    Color? completeSwipeBackground,
    Color? overdueColor,
    Color? dueTodayColor,
    Color? dueSoonColor,
  }) {
    return AppThemeExtension(
      priorityLow: priorityLow ?? this.priorityLow,
      priorityMedium: priorityMedium ?? this.priorityMedium,
      priorityHigh: priorityHigh ?? this.priorityHigh,
      completedOverlay: completedOverlay ?? this.completedOverlay,
      dismissBackground: dismissBackground ?? this.dismissBackground,
      completeSwipeBackground:
          completeSwipeBackground ?? this.completeSwipeBackground,
      overdueColor: overdueColor ?? this.overdueColor,
      dueTodayColor: dueTodayColor ?? this.dueTodayColor,
      dueSoonColor: dueSoonColor ?? this.dueSoonColor,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other == null) return this;
    return AppThemeExtension(
      priorityLow: Color.lerp(priorityLow, other.priorityLow, t)!,
      priorityMedium: Color.lerp(priorityMedium, other.priorityMedium, t)!,
      priorityHigh: Color.lerp(priorityHigh, other.priorityHigh, t)!,
      completedOverlay:
          Color.lerp(completedOverlay, other.completedOverlay, t)!,
      dismissBackground:
          Color.lerp(dismissBackground, other.dismissBackground, t)!,
      completeSwipeBackground:
          Color.lerp(completeSwipeBackground, other.completeSwipeBackground, t)!,
      overdueColor: Color.lerp(overdueColor, other.overdueColor, t)!,
      dueTodayColor: Color.lerp(dueTodayColor, other.dueTodayColor, t)!,
      dueSoonColor: Color.lerp(dueSoonColor, other.dueSoonColor, t)!,
    );
  }
}