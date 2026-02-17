import 'package:equatable/equatable.dart';

/// Pure domain entity representing a todo item.
class Todo extends Equatable {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final int priority;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime updatedAt;
  final bool isArchived;
  final DateTime? archivedAt;
  final int estimatedPomodoros;

  const Todo({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.priority = 1,
    required this.createdAt,
    this.dueDate,
    required this.updatedAt,
    this.isArchived = false,
    this.archivedAt,
    this.estimatedPomodoros = 0,
  });

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    int? priority,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? updatedAt,
    bool? isArchived,
    DateTime? archivedAt,
    int? estimatedPomodoros,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
      archivedAt: archivedAt ?? this.archivedAt,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
    );
  }

  /// Returns true if this due date has a specific time set (not midnight).
  bool get hasTime => dueDate != null && (dueDate!.hour != 0 || dueDate!.minute != 0);

  /// Returns true if the todo is past due and not completed.
  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();

    // If time is set, compare full datetime
    if (hasTime) {
      return dueDate!.isBefore(now);
    }

    // Otherwise compare dates only
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final today = DateTime(now.year, now.month, now.day);
    return dueDay.isBefore(today);
  }

  /// Returns true if the todo is due today and not completed.
  bool get isDueToday {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final today = DateTime(now.year, now.month, now.day);
    return dueDay.isAtSameMomentAs(today) && !isOverdue;
  }

  /// Returns true if the todo is due within 3 days (not overdue, not today).
  bool get isDueSoon {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    final today = DateTime(now.year, now.month, now.day);
    final threeDaysFromNow = today.add(const Duration(days: 3));
    return dueDay.isAfter(today) && !dueDay.isAfter(threeDaysFromNow);
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        isCompleted,
        priority,
        createdAt,
        dueDate,
        updatedAt,
        isArchived,
        archivedAt,
        estimatedPomodoros,
      ];
}
