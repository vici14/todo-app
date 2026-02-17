import 'package:equatable/equatable.dart';

import '../../../domain/entities/habit.dart';

sealed class HabitEvent extends Equatable {
  const HabitEvent();

  @override
  List<Object?> get props => [];
}

class HabitsLoaded extends HabitEvent {
  const HabitsLoaded();
}

class HabitCreated extends HabitEvent {
  final String title;
  final int weeklyTarget;
  final String? description;

  const HabitCreated({
    required this.title,
    required this.weeklyTarget,
    this.description,
  });

  @override
  List<Object?> get props => [title, weeklyTarget, description];
}

class HabitUpdated extends HabitEvent {
  final Habit habit;

  const HabitUpdated(this.habit);

  @override
  List<Object?> get props => [habit];
}

class HabitArchived extends HabitEvent {
  final String habitId;

  const HabitArchived(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class HabitCompleted extends HabitEvent {
  final String habitId;
  final String? note;

  const HabitCompleted(this.habitId, {this.note});

  @override
  List<Object?> get props => [habitId, note];
}

class HabitCompletionUndone extends HabitEvent {
  final String completionId;
  final String habitId;

  const HabitCompletionUndone(this.completionId, {required this.habitId});

  @override
  List<Object?> get props => [completionId, habitId];
}

class HabitRestored extends HabitEvent {
  final String habitId;

  const HabitRestored(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class ArchivedHabitsToggled extends HabitEvent {
  const ArchivedHabitsToggled();
}

/// Internal event for stream updates - not part of public API.
final class HabitsStreamUpdated extends HabitEvent {
  final List<Habit> habits;
  final Object? error;

  const HabitsStreamUpdated(this.habits, {this.error});

  @override
  List<Object?> get props => [habits, error];
}
