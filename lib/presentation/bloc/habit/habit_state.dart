import 'package:equatable/equatable.dart';

import '../../../domain/entities/habit.dart';
import '../../../domain/entities/habit_completion.dart';

enum HabitStatus { initial, loading, loaded, error }

class HabitState extends Equatable {
  final List<Habit> habits;
  final Map<String, int> weeklyProgress;
  final HabitStatus status;
  final String? errorMessage;
  final HabitCompletion? recentCompletion;
  final bool showArchived;

  const HabitState({
    this.habits = const [],
    this.weeklyProgress = const {},
    this.status = HabitStatus.initial,
    this.errorMessage,
    this.recentCompletion,
    this.showArchived = false,
  });

  List<Habit> get activeHabits =>
      habits.where((h) => !h.isArchived).toList();

  List<Habit> get archivedHabits =>
      habits.where((h) => h.isArchived).toList();

  List<Habit> get displayedHabits =>
      showArchived ? archivedHabits : activeHabits;

  int progressFor(String habitId) => weeklyProgress[habitId] ?? 0;

  HabitState copyWith({
    List<Habit>? habits,
    Map<String, int>? weeklyProgress,
    HabitStatus? status,
    String? errorMessage,
    HabitCompletion? recentCompletion,
    bool? showArchived,
  }) {
    return HabitState(
      habits: habits ?? this.habits,
      weeklyProgress: weeklyProgress ?? this.weeklyProgress,
      status: status ?? this.status,
      errorMessage: errorMessage,
      recentCompletion: recentCompletion,
      showArchived: showArchived ?? this.showArchived,
    );
  }

  @override
  List<Object?> get props => [
        habits,
        weeklyProgress,
        status,
        errorMessage,
        recentCompletion,
        showArchived,
      ];
}
