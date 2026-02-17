import '../entities/habit.dart';
import '../entities/habit_completion.dart';

abstract class HabitRepository {
  Future<List<Habit>> getHabits({bool includeArchived = false});
  Future<Habit?> getHabitById(String id);
  Future<Habit> createHabit({
    required String title,
    required int weeklyTarget,
    String? description,
  });
  Future<void> updateHabit(Habit habit);
  Future<void> archiveHabit(String id);
  Stream<List<Habit>> watchHabits();

  Future<HabitCompletion> completeHabit(String habitId, {String? note});
  Future<void> undoCompletion(String completionId);
  Future<int> getWeeklyCompletionCount(String habitId, DateTime weekStart);
  Future<List<HabitCompletion>> getCompletionsForHabit(
    String habitId, {
    DateTime? from,
    DateTime? to,
  });
}
