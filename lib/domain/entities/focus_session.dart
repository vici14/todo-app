import 'package:equatable/equatable.dart';

/// Type of focus session in a pomodoro workflow.
enum FocusSessionType {
  work,
  shortBreak,
  longBreak;

  /// Duration in seconds for this session type.
  int get durationSeconds {
    switch (this) {
      case FocusSessionType.work:
        return 25 * 60; // 25 minutes
      case FocusSessionType.shortBreak:
        return 5 * 60; // 5 minutes
      case FocusSessionType.longBreak:
        return 15 * 60; // 15 minutes
    }
  }

  String get label {
    switch (this) {
      case FocusSessionType.work:
        return 'Focus';
      case FocusSessionType.shortBreak:
        return 'Short Break';
      case FocusSessionType.longBreak:
        return 'Long Break';
    }
  }
}

/// Represents a single focus session (work period or break).
class FocusSession extends Equatable {
  final String id;
  final String? todoId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final FocusSessionType type;
  final DateTime createdAt;

  const FocusSession({
    required this.id,
    this.todoId,
    required this.startedAt,
    this.endedAt,
    required this.type,
    required this.createdAt,
  });

  /// Returns the duration of the session, or time since start if still active.
  Duration get duration {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }

  /// Returns true if this session is still active (not ended).
  bool get isActive => endedAt == null;

  /// Returns true if this was a completed work session.
  bool get isCompletedPomodoro =>
      type == FocusSessionType.work && endedAt != null;

  FocusSession copyWith({
    String? id,
    String? todoId,
    DateTime? startedAt,
    DateTime? endedAt,
    FocusSessionType? type,
    DateTime? createdAt,
  }) {
    return FocusSession(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, todoId, startedAt, endedAt, type, createdAt];
}
