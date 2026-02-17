import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/habit.dart' as domain;
import '../../domain/entities/habit_completion.dart' as domain;
import '../../domain/repositories/habit_repository.dart';
import '../datasources/local/database.dart';

class HabitRepositoryImpl implements HabitRepository {
  final AppDatabase _database;
  final Uuid _uuid;

  HabitRepositoryImpl(this._database, this._uuid);

  @override
  Future<List<domain.Habit>> getHabits({bool includeArchived = false}) async {
    final habits = await _database.getHabits(includeArchived: includeArchived);
    return habits.map(_mapHabitToDomain).toList();
  }

  @override
  Future<domain.Habit?> getHabitById(String id) async {
    final habit = await _database.getHabitById(id);
    return habit != null ? _mapHabitToDomain(habit) : null;
  }

  @override
  Future<domain.Habit> createHabit({
    required String title,
    required int weeklyTarget,
    String? description,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    final habit = HabitsCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      weeklyTarget: Value(weeklyTarget),
      createdAt: Value(now),
      updatedAt: Value(now),
    );
    await _database.insertHabit(habit);
    final created = await _database.getHabitById(id);
    return _mapHabitToDomain(created!);
  }

  @override
  Future<void> updateHabit(domain.Habit habit) async {
    await _database.updateHabit(
      habit.id,
      HabitsCompanion(
        title: Value(habit.title),
        description: Value(habit.description),
        weeklyTarget: Value(habit.weeklyTarget),
        isArchived: Value(habit.isArchived),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> archiveHabit(String id) async {
    await _database.archiveHabit(id);
  }

  @override
  Stream<List<domain.Habit>> watchHabits() {
    return _database.watchHabits().map(
          (habits) => habits.map(_mapHabitToDomain).toList(),
        );
  }

  @override
  Future<domain.HabitCompletion> completeHabit(
    String habitId, {
    String? note,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    final completion = HabitCompletionsCompanion(
      id: Value(id),
      habitId: Value(habitId),
      completedAt: Value(now),
      note: Value(note),
    );
    await _database.insertHabitCompletion(completion);
    return domain.HabitCompletion(
      id: id,
      habitId: habitId,
      completedAt: now,
      note: note,
    );
  }

  @override
  Future<void> undoCompletion(String completionId) async {
    await _database.deleteHabitCompletion(completionId);
  }

  @override
  Future<int> getWeeklyCompletionCount(String habitId, DateTime weekStart) async {
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _database.countCompletionsInRange(habitId, weekStart, weekEnd);
  }

  @override
  Future<List<domain.HabitCompletion>> getCompletionsForHabit(
    String habitId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final completions = await _database.getCompletionsForHabit(
      habitId,
      from: from,
      to: to,
    );
    return completions.map(_mapCompletionToDomain).toList();
  }

  domain.Habit _mapHabitToDomain(Habit habit) {
    return domain.Habit(
      id: habit.id,
      title: habit.title,
      description: habit.description,
      weeklyTarget: habit.weeklyTarget,
      isArchived: habit.isArchived,
      createdAt: habit.createdAt,
      updatedAt: habit.updatedAt,
    );
  }

  domain.HabitCompletion _mapCompletionToDomain(HabitCompletion completion) {
    return domain.HabitCompletion(
      id: completion.id,
      habitId: completion.habitId,
      completedAt: completion.completedAt,
      note: completion.note,
    );
  }
}
