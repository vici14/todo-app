import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/habit.dart';
import '../../../domain/repositories/habit_repository.dart';
import 'habit_event.dart';
import 'habit_state.dart';

class HabitBloc extends Bloc<HabitEvent, HabitState> {
  final HabitRepository _habitRepository;
  StreamSubscription<List<Habit>>? _habitsSubscription;

  HabitBloc({required HabitRepository habitRepository})
      : _habitRepository = habitRepository,
        super(const HabitState()) {
    on<HabitsLoaded>(_onHabitsLoaded);
    on<HabitsStreamUpdated>(_onHabitsUpdated);
    on<HabitCreated>(_onHabitCreated);
    on<HabitUpdated>(_onHabitUpdated);
    on<HabitArchived>(_onHabitArchived);
    on<HabitRestored>(_onHabitRestored);
    on<HabitCompleted>(_onHabitCompleted);
    on<HabitCompletionUndone>(_onHabitCompletionUndone);
    on<ArchivedHabitsToggled>(_onArchivedHabitsToggled);
  }

  Future<void> _onHabitsLoaded(
    HabitsLoaded event,
    Emitter<HabitState> emit,
  ) async {
    emit(state.copyWith(status: HabitStatus.loading));

    await _habitsSubscription?.cancel();
    _habitsSubscription = _habitRepository.watchHabits().listen(
      (habits) => add(HabitsStreamUpdated(habits)),
      onError: (error) => add(HabitsStreamUpdated(const [], error: error)),
    );

    try {
      final habits = await _habitRepository.getHabits(includeArchived: true);
      final progress = await _loadWeeklyProgress(habits);
      emit(state.copyWith(
        habits: habits,
        weeklyProgress: progress,
        status: HabitStatus.loaded,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHabitsUpdated(
    HabitsStreamUpdated event,
    Emitter<HabitState> emit,
  ) async {
    if (event.error != null) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: event.error.toString(),
      ));
      return;
    }

    final progress = await _loadWeeklyProgress(event.habits);
    emit(state.copyWith(
      habits: event.habits,
      weeklyProgress: progress,
      status: HabitStatus.loaded,
    ));
  }

  Future<void> _onHabitCreated(
    HabitCreated event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await _habitRepository.createHabit(
        title: event.title,
        weeklyTarget: event.weeklyTarget,
        description: event.description,
      );
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHabitUpdated(
    HabitUpdated event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await _habitRepository.updateHabit(event.habit);
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHabitArchived(
    HabitArchived event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await _habitRepository.archiveHabit(event.habitId);
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHabitRestored(
    HabitRestored event,
    Emitter<HabitState> emit,
  ) async {
    try {
      final habit = await _habitRepository.getHabitById(event.habitId);
      if (habit != null) {
        await _habitRepository.updateHabit(habit.copyWith(isArchived: false));
      }
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHabitCompleted(
    HabitCompleted event,
    Emitter<HabitState> emit,
  ) async {
    try {
      final completion = await _habitRepository.completeHabit(
        event.habitId,
        note: event.note,
      );

      final newProgress = Map<String, int>.from(state.weeklyProgress);
      newProgress[event.habitId] = (newProgress[event.habitId] ?? 0) + 1;

      emit(state.copyWith(
        weeklyProgress: newProgress,
        recentCompletion: completion,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onHabitCompletionUndone(
    HabitCompletionUndone event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await _habitRepository.undoCompletion(event.completionId);

      final newProgress = Map<String, int>.from(state.weeklyProgress);
      final current = newProgress[event.habitId] ?? 0;
      if (current > 0) {
        newProgress[event.habitId] = current - 1;
      }

      emit(state.copyWith(
        weeklyProgress: newProgress,
        recentCompletion: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HabitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onArchivedHabitsToggled(
    ArchivedHabitsToggled event,
    Emitter<HabitState> emit,
  ) {
    emit(state.copyWith(showArchived: !state.showArchived));
  }

  Future<Map<String, int>> _loadWeeklyProgress(List<Habit> habits) async {
    final weekStart = _getWeekStart(DateTime.now());
    final progress = <String, int>{};

    for (final habit in habits) {
      progress[habit.id] = await _habitRepository.getWeeklyCompletionCount(
        habit.id,
        weekStart,
      );
    }

    return progress;
  }

  DateTime _getWeekStart(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    final monday = date.subtract(Duration(days: daysFromMonday));
    return DateTime(monday.year, monday.month, monday.day);
  }

  @override
  Future<void> close() {
    _habitsSubscription?.cancel();
    return super.close();
  }
}
