# #021: Pomodoro Timer UI

**Priority**: P1 | **Size**: M | **Epic**: Focus System

## User Story
As a user, I want a pomodoro timer so I can work in focused 25-minute intervals with breaks.

## Acceptance Criteria
- [ ] 25-minute work sessions, 5-minute short breaks, 15-minute long breaks
- [ ] Visual countdown with circular progress
- [ ] Start, pause, resume, cancel controls
- [ ] Optional todo selection for session
- [ ] Auto-suggest break after work session
- [ ] Long break after 4 pomodoros

## Timer Durations

| Session Type | Duration |
|--------------|----------|
| Work | 25 minutes |
| Short Break | 5 minutes |
| Long Break | 15 minutes |

## BLoC State

```dart
enum TimerStatus { idle, running, paused, completed }

class FocusState extends Equatable {
  final Sprint? currentSprint;
  final FocusSession? activeSession;
  final Todo? activeTodo;
  final TimerStatus timerStatus;
  final int remainingSeconds;
  final int completedPomodorosToday;
  final int sprintProgress;
  final int pomodoroCount; // resets after long break
}
```

## BLoC Events

```dart
FocusInitialized
FocusSessionStarted({String? todoId})
FocusSessionPaused
FocusSessionResumed
FocusSessionCompleted
FocusSessionCancelled
FocusBreakStarted({bool isLong})
FocusTimerTicked
SprintTargetUpdated(int target)
```

## Technical Tasks
- [ ] Create `lib/presentation/bloc/focus/focus_event.dart`
- [ ] Create `lib/presentation/bloc/focus/focus_state.dart`
- [ ] Create `lib/presentation/bloc/focus/focus_bloc.dart` with timer logic
- [ ] Create `lib/presentation/pages/focus_timer_page.dart`
- [ ] Add `/focus` route to app router
- [ ] Add navigation from home page

## UI Components

```
┌─────────────────────────────────┐
│         Focus Timer             │
├─────────────────────────────────┤
│                                 │
│      ┌───────────────┐          │
│      │               │          │
│      │    24:35      │          │
│      │               │          │
│      └───────────────┘          │
│        ▶️  ⏸️  ⏹️                │
│                                 │
│   Working on: Build feature     │
│                                 │
│   Sprint: 12/20 🍅              │
└─────────────────────────────────┘
```

## Files
- `lib/presentation/bloc/focus/focus_event.dart` (new)
- `lib/presentation/bloc/focus/focus_state.dart` (new)
- `lib/presentation/bloc/focus/focus_bloc.dart` (new)
- `lib/presentation/pages/focus_timer_page.dart` (new)
- `lib/app.dart` (modify - add route)

## Dependencies
- #019 Sprint Entity
- #020 FocusSession Entity and Repository

## Notes
- Use `Stream.periodic` for timer ticks
- Consider background execution and notifications
- Haptic feedback on session complete
