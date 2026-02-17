import 'package:equatable/equatable.dart';

import '../../../domain/entities/focus_session.dart';
import '../../../domain/entities/sprint.dart';
import '../../../domain/entities/todo.dart';

enum TimerStatus { idle, running, paused, completed }

enum FocusStatus { initial, loading, ready, error }

final class FocusState extends Equatable {
  final FocusStatus status;
  final Sprint? currentSprint;
  final FocusSession? activeSession;
  final Todo? selectedTodo;
  final TimerStatus timerStatus;
  final int remainingSeconds;
  final int completedPomodorosToday;
  final int sprintProgress;
  final int pomodoroCount; // Consecutive pomodoros, resets after long break
  final String? errorMessage;

  const FocusState({
    this.status = FocusStatus.initial,
    this.currentSprint,
    this.activeSession,
    this.selectedTodo,
    this.timerStatus = TimerStatus.idle,
    this.remainingSeconds = 0,
    this.completedPomodorosToday = 0,
    this.sprintProgress = 0,
    this.pomodoroCount = 0,
    this.errorMessage,
  });

  /// Returns the current session type label for display.
  String get sessionTypeLabel {
    if (activeSession == null) return 'Ready to focus';
    return activeSession!.type.label;
  }

  /// Returns true if a long break is suggested (after 4 pomodoros).
  bool get shouldSuggestLongBreak => pomodoroCount >= 4;

  /// Returns progress percentage for the sprint (0.0 to 1.0).
  double get sprintProgressPercent {
    if (currentSprint == null || currentSprint!.targetPomodoros == 0) {
      return 0.0;
    }
    return (sprintProgress / currentSprint!.targetPomodoros).clamp(0.0, 1.0);
  }

  /// Returns the timer progress (0.0 to 1.0) for circular indicator.
  double get timerProgress {
    if (activeSession == null || remainingSeconds <= 0) return 1.0;
    final total = activeSession!.type.durationSeconds;
    return (total - remainingSeconds) / total;
  }

  /// Returns formatted time string (MM:SS).
  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Returns true if we can start a new session.
  bool get canStartSession =>
      timerStatus == TimerStatus.idle || timerStatus == TimerStatus.completed;

  /// Returns true if the timer is actively counting down.
  bool get isTimerRunning => timerStatus == TimerStatus.running;

  FocusState copyWith({
    FocusStatus? status,
    Sprint? currentSprint,
    FocusSession? activeSession,
    bool clearActiveSession = false,
    Todo? selectedTodo,
    bool clearSelectedTodo = false,
    TimerStatus? timerStatus,
    int? remainingSeconds,
    int? completedPomodorosToday,
    int? sprintProgress,
    int? pomodoroCount,
    String? errorMessage,
  }) {
    return FocusState(
      status: status ?? this.status,
      currentSprint: currentSprint ?? this.currentSprint,
      activeSession:
          clearActiveSession ? null : (activeSession ?? this.activeSession),
      selectedTodo:
          clearSelectedTodo ? null : (selectedTodo ?? this.selectedTodo),
      timerStatus: timerStatus ?? this.timerStatus,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      completedPomodorosToday:
          completedPomodorosToday ?? this.completedPomodorosToday,
      sprintProgress: sprintProgress ?? this.sprintProgress,
      pomodoroCount: pomodoroCount ?? this.pomodoroCount,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentSprint,
        activeSession,
        selectedTodo,
        timerStatus,
        remainingSeconds,
        completedPomodorosToday,
        sprintProgress,
        pomodoroCount,
        errorMessage,
      ];
}
