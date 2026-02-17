import 'package:equatable/equatable.dart';

/// Represents a weekly productivity sprint with a target number of pomodoros.
class Sprint extends Equatable {
  final String id;
  final DateTime weekStart;
  final int targetPomodoros;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Sprint({
    required this.id,
    required this.weekStart,
    this.targetPomodoros = 20,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Returns the end of the sprint week (Sunday 23:59:59).
  DateTime get weekEnd => weekStart.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

  /// Returns true if this sprint is for the current week.
  bool get isCurrentWeek {
    final now = DateTime.now();
    final currentWeekStart = _getWeekStart(now);
    return weekStart.year == currentWeekStart.year &&
        weekStart.month == currentWeekStart.month &&
        weekStart.day == currentWeekStart.day;
  }

  Sprint copyWith({
    String? id,
    DateTime? weekStart,
    int? targetPomodoros,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Sprint(
      id: id ?? this.id,
      weekStart: weekStart ?? this.weekStart,
      targetPomodoros: targetPomodoros ?? this.targetPomodoros,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Returns the Monday of the week containing [date] (ISO 8601).
  static DateTime _getWeekStart(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    final monday = date.subtract(Duration(days: daysFromMonday));
    return DateTime(monday.year, monday.month, monday.day);
  }

  /// Creates the week start date for the current week.
  static DateTime currentWeekStart() => _getWeekStart(DateTime.now());

  @override
  List<Object?> get props => [id, weekStart, targetPomodoros, createdAt, updatedAt];
}
