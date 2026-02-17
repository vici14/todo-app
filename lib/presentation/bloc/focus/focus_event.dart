import 'package:equatable/equatable.dart';

sealed class FocusEvent extends Equatable {
  const FocusEvent();

  @override
  List<Object?> get props => [];
}

/// Initialize focus bloc and load current sprint/session.
final class FocusInitialized extends FocusEvent {
  const FocusInitialized();
}

/// Start a new focus (work) session.
final class FocusSessionStarted extends FocusEvent {
  final String? todoId;

  const FocusSessionStarted({this.todoId});

  @override
  List<Object?> get props => [todoId];
}

/// Pause the current timer.
final class FocusSessionPaused extends FocusEvent {
  const FocusSessionPaused();
}

/// Resume the paused timer.
final class FocusSessionResumed extends FocusEvent {
  const FocusSessionResumed();
}

/// Mark the current session as completed.
final class FocusSessionCompleted extends FocusEvent {
  const FocusSessionCompleted();
}

/// Cancel the current session without saving.
final class FocusSessionCancelled extends FocusEvent {
  const FocusSessionCancelled();
}

/// Start a break session.
final class FocusBreakStarted extends FocusEvent {
  final bool isLong;

  const FocusBreakStarted({this.isLong = false});

  @override
  List<Object?> get props => [isLong];
}

/// Timer tick - called every second by the timer stream.
final class FocusTimerTicked extends FocusEvent {
  const FocusTimerTicked();
}

/// Update the sprint's target pomodoros.
final class SprintTargetUpdated extends FocusEvent {
  final int target;

  const SprintTargetUpdated(this.target);

  @override
  List<Object?> get props => [target];
}

/// App lifecycle changed (used for auto-pause on background).
final class FocusAppLifecycleChanged extends FocusEvent {
  final bool isInForeground;

  const FocusAppLifecycleChanged(this.isInForeground);

  @override
  List<Object?> get props => [isInForeground];
}

/// Select a todo to focus on.
final class FocusTodoSelected extends FocusEvent {
  final String? todoId;

  const FocusTodoSelected(this.todoId);

  @override
  List<Object?> get props => [todoId];
}
