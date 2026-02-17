import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/focus_session.dart';
import '../../../domain/repositories/focus_repository.dart';
import '../../../domain/repositories/todo_repository.dart';
import 'focus_event.dart';
import 'focus_state.dart';

class FocusBloc extends Bloc<FocusEvent, FocusState> {
  final FocusRepository _focusRepository;
  final TodoRepository _todoRepository;

  StreamSubscription<void>? _timerSubscription;

  FocusBloc({
    required FocusRepository focusRepository,
    required TodoRepository todoRepository,
  })  : _focusRepository = focusRepository,
        _todoRepository = todoRepository,
        super(const FocusState()) {
    on<FocusInitialized>(_onInitialized);
    on<FocusSessionStarted>(_onSessionStarted);
    on<FocusSessionPaused>(_onSessionPaused);
    on<FocusSessionResumed>(_onSessionResumed);
    on<FocusSessionCompleted>(_onSessionCompleted);
    on<FocusSessionCancelled>(_onSessionCancelled);
    on<FocusBreakStarted>(_onBreakStarted);
    on<FocusTimerTicked>(_onTimerTicked);
    on<SprintTargetUpdated>(_onSprintTargetUpdated);
    on<FocusAppLifecycleChanged>(_onAppLifecycleChanged);
    on<FocusTodoSelected>(_onTodoSelected);
  }

  Future<void> _onInitialized(
    FocusInitialized event,
    Emitter<FocusState> emit,
  ) async {
    emit(state.copyWith(status: FocusStatus.loading));

    try {
      final sprint = await _focusRepository.getOrCreateCurrentSprint();
      final activeSession = await _focusRepository.getActiveSession();
      final sprintProgress =
          await _focusRepository.getCompletedPomodorosForSprint(sprint);
      final todayCount = await _focusRepository.getCompletedPomodorosToday();

      emit(state.copyWith(
        status: FocusStatus.ready,
        currentSprint: sprint,
        activeSession: activeSession,
        sprintProgress: sprintProgress,
        completedPomodorosToday: todayCount,
        timerStatus: activeSession != null ? TimerStatus.running : TimerStatus.idle,
        remainingSeconds: activeSession != null
            ? _calculateRemainingSeconds(activeSession)
            : 0,
      ));

      if (activeSession != null) {
        _startTimer();
      }
    } catch (e) {
      emit(state.copyWith(
        status: FocusStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSessionStarted(
    FocusSessionStarted event,
    Emitter<FocusState> emit,
  ) async {
    try {
      final session = await _focusRepository.startSession(
        todoId: event.todoId ?? state.selectedTodo?.id,
        type: FocusSessionType.work,
      );

      emit(state.copyWith(
        activeSession: session,
        timerStatus: TimerStatus.running,
        remainingSeconds: session.type.durationSeconds,
      ));

      _startTimer();
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onSessionPaused(
    FocusSessionPaused event,
    Emitter<FocusState> emit,
  ) {
    _timerSubscription?.cancel();
    emit(state.copyWith(timerStatus: TimerStatus.paused));
  }

  void _onSessionResumed(
    FocusSessionResumed event,
    Emitter<FocusState> emit,
  ) {
    emit(state.copyWith(timerStatus: TimerStatus.running));
    _startTimer();
  }

  Future<void> _onSessionCompleted(
    FocusSessionCompleted event,
    Emitter<FocusState> emit,
  ) async {
    _timerSubscription?.cancel();
    final session = state.activeSession;
    if (session == null) return;

    try {
      await _focusRepository.endSession(session.id);

      final isWorkSession = session.type == FocusSessionType.work;
      final newPomodoroCount =
          isWorkSession ? state.pomodoroCount + 1 : state.pomodoroCount;
      final newSprintProgress =
          isWorkSession ? state.sprintProgress + 1 : state.sprintProgress;
      final newTodayCount = isWorkSession
          ? state.completedPomodorosToday + 1
          : state.completedPomodorosToday;

      // Reset pomodoro count after long break
      final resetCount =
          !isWorkSession && session.type == FocusSessionType.longBreak;

      emit(state.copyWith(
        timerStatus: TimerStatus.completed,
        clearActiveSession: true,
        pomodoroCount: resetCount ? 0 : newPomodoroCount,
        sprintProgress: newSprintProgress,
        completedPomodorosToday: newTodayCount,
        remainingSeconds: 0,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onSessionCancelled(
    FocusSessionCancelled event,
    Emitter<FocusState> emit,
  ) async {
    _timerSubscription?.cancel();
    final session = state.activeSession;
    if (session == null) return;

    try {
      await _focusRepository.cancelSession(session.id);
      emit(state.copyWith(
        timerStatus: TimerStatus.idle,
        clearActiveSession: true,
        remainingSeconds: 0,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onBreakStarted(
    FocusBreakStarted event,
    Emitter<FocusState> emit,
  ) async {
    try {
      final type =
          event.isLong ? FocusSessionType.longBreak : FocusSessionType.shortBreak;
      final session = await _focusRepository.startSession(type: type);

      emit(state.copyWith(
        activeSession: session,
        timerStatus: TimerStatus.running,
        remainingSeconds: session.type.durationSeconds,
      ));

      _startTimer();
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onTimerTicked(
    FocusTimerTicked event,
    Emitter<FocusState> emit,
  ) {
    if (state.timerStatus != TimerStatus.running) return;

    final remaining = state.remainingSeconds - 1;
    if (remaining <= 0) {
      add(const FocusSessionCompleted());
    } else {
      emit(state.copyWith(remainingSeconds: remaining));
    }
  }

  Future<void> _onSprintTargetUpdated(
    SprintTargetUpdated event,
    Emitter<FocusState> emit,
  ) async {
    final sprint = state.currentSprint;
    if (sprint == null) return;

    try {
      final updated = sprint.copyWith(
        targetPomodoros: event.target,
        updatedAt: DateTime.now(),
      );
      await _focusRepository.updateSprint(updated);
      emit(state.copyWith(currentSprint: updated));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onAppLifecycleChanged(
    FocusAppLifecycleChanged event,
    Emitter<FocusState> emit,
  ) {
    if (!event.isInForeground && state.timerStatus == TimerStatus.running) {
      add(const FocusSessionPaused());
    }
  }

  Future<void> _onTodoSelected(
    FocusTodoSelected event,
    Emitter<FocusState> emit,
  ) async {
    if (event.todoId == null) {
      emit(state.copyWith(clearSelectedTodo: true));
      return;
    }

    try {
      final todo = await _todoRepository.getTodoById(event.todoId!);
      emit(state.copyWith(selectedTodo: todo));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _startTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = Stream.periodic(
      const Duration(seconds: 1),
    ).listen((_) {
      add(const FocusTimerTicked());
    });
  }

  int _calculateRemainingSeconds(FocusSession session) {
    final elapsed = DateTime.now().difference(session.startedAt).inSeconds;
    final total = session.type.durationSeconds;
    return (total - elapsed).clamp(0, total);
  }

  @override
  Future<void> close() {
    _timerSubscription?.cancel();
    return super.close();
  }
}
