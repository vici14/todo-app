import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/local/shared_storage.dart';
import '../../../domain/entities/focus_session.dart';
import '../../../domain/repositories/focus_repository.dart';
import '../../../domain/repositories/todo_repository.dart';
import 'focus_event.dart';
import 'focus_state.dart';

class FocusBloc extends Bloc<FocusEvent, FocusState> {
  final FocusRepository _focusRepository;
  final TodoRepository _todoRepository;
  final SharedWidgetStorage _widgetStorage;

  StreamSubscription<void>? _timerSubscription;
  int _ticksSinceLastWidgetUpdate = 0;

  FocusBloc({
    required FocusRepository focusRepository,
    required TodoRepository todoRepository,
    required SharedWidgetStorage widgetStorage,
  })  : _focusRepository = focusRepository,
        _todoRepository = todoRepository,
        _widgetStorage = widgetStorage,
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

      final newState = state.copyWith(
        activeSession: session,
        timerStatus: TimerStatus.running,
        remainingSeconds: session.type.durationSeconds,
      );
      emit(newState);

      _startTimer();
      _syncWidgetSessionData(newState);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onSessionPaused(
    FocusSessionPaused event,
    Emitter<FocusState> emit,
  ) {
    _timerSubscription?.cancel();
    final newState = state.copyWith(timerStatus: TimerStatus.paused);
    emit(newState);
    _syncWidgetSessionData(newState);
  }

  void _onSessionResumed(
    FocusSessionResumed event,
    Emitter<FocusState> emit,
  ) {
    final newState = state.copyWith(timerStatus: TimerStatus.running);
    emit(newState);
    _startTimer();
    _syncWidgetSessionData(newState);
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

      final newState = state.copyWith(
        timerStatus: TimerStatus.completed,
        clearActiveSession: true,
        pomodoroCount: resetCount ? 0 : newPomodoroCount,
        sprintProgress: newSprintProgress,
        completedPomodorosToday: newTodayCount,
        remainingSeconds: 0,
      );
      emit(newState);
      _syncWidgetSessionData(newState);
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
      final newState = state.copyWith(
        timerStatus: TimerStatus.idle,
        clearActiveSession: true,
        remainingSeconds: 0,
      );
      emit(newState);
      _syncWidgetSessionData(newState);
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

      final newState = state.copyWith(
        activeSession: session,
        timerStatus: TimerStatus.running,
        remainingSeconds: session.type.durationSeconds,
      );
      emit(newState);

      _startTimer();
      _syncWidgetSessionData(newState);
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
      final newState = state.copyWith(remainingSeconds: remaining);
      emit(newState);

      // Update widget every 5 seconds to avoid excessive writes
      _ticksSinceLastWidgetUpdate++;
      if (_ticksSinceLastWidgetUpdate >= 5) {
        _ticksSinceLastWidgetUpdate = 0;
        _syncWidgetSessionData(newState);
      }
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

  Future<void> _syncWidgetSessionData(FocusState state) async {
    final todos = await _todoRepository.getTodos();
    final sprint = state.currentSprint;

    SprintWidgetData? sprintData;
    if (sprint != null) {
      sprintData = SprintWidgetData.fromSprint(sprint, state.sprintProgress);
    }

    ActiveSessionWidgetData? sessionData;
    if (state.activeSession != null && state.timerStatus != TimerStatus.idle) {
      sessionData = ActiveSessionWidgetData(
        type: state.activeSession!.type.name,
        remainingSeconds: state.remainingSeconds,
        todoId: state.activeSession!.todoId,
        todoTitle: state.selectedTodo?.title,
      );
    }

    await _widgetStorage.updateWidgetData(
      todos,
      sprint: sprintData,
      activeSession: sessionData,
    );
  }

  @override
  Future<void> close() {
    _timerSubscription?.cancel();
    return super.close();
  }
}
