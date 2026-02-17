# #028: Widget Quick Start Timer

**Priority**: P2 | **Size**: M | **Epic**: Native Widget Updates | **Status**: ✅ Done

## User Story
As a user, I want to start a focus session from my widget so I can begin working without opening the app.

## Acceptance Criteria
- [x] Quick start button on widget
- [x] Deep link to open focus timer
- [x] Option to start on specific todo
- [x] Show active session state on widget
- [x] Stop/pause controls (if active)

## Deep Link Scheme

```
todoapp://focus                    # Open focus timer
todoapp://focus/start              # Start free focus
todoapp://focus/start?todoId=xxx   # Start focus on todo
todoapp://focus/pause              # Pause active session
todoapp://focus/stop               # Stop active session
```

## Widget States

### Idle State
```
┌─────────────────────────────────┐
│ 🍅 Focus Timer                  │
│                                 │
│     [▶️ Start Focus]            │
│                                 │
│ Sprint: 12/20                   │
└─────────────────────────────────┘
```

### Active State
```
┌─────────────────────────────────┐
│ 🍅 Focus Timer                  │
│                                 │
│     24:35 remaining             │
│     "Build feature"             │
│                                 │
│   [⏸️ Pause]  [⏹️ Stop]         │
└─────────────────────────────────┘
```

## Technical Tasks
- [x] Add focus deep links to `lib/core/platform/deep_link_handler.dart`
- [x] Update `lib/app.dart` to handle focus routes
- [x] Add quick start button to iOS widget
- [x] Add quick start button to Android widget
- [x] Show active session in widget data (`activeSession` in JSON)
- [x] Handle pause/stop deep links
- [x] Sync FocusBloc state changes to widget storage

## Implementation Summary

### Flutter Changes
- **`deep_link_handler.dart`**: Added `FocusBloc` dependency and focus route parsing
- **`shared_storage.dart`**: Added `ActiveSessionWidgetData` class with type, remainingSeconds, todoId, todoTitle
- **`focus_bloc.dart`**: Syncs active session to widget storage on state changes (every 5s tick + start/stop/pause)

### iOS Changes
- **`SharedDataManager.swift`**: Added `ActiveSession` struct with formatting helpers
- **`TodoWidgetView.swift`**: Added `FocusIdleView` (Start button) and `FocusSessionView` (timer + controls)

### Android Changes
- **`SharedDataHelper.kt`**: Added `ActiveSession` data class
- **`TodoWidgetProvider.kt`**: Added focus section UI with Start/Pause/Stop buttons
- **`todo_widget.xml`**: Added focus layout containers

## Files Modified
- `lib/core/platform/deep_link_handler.dart`
- `lib/data/datasources/local/shared_storage.dart`
- `lib/presentation/bloc/focus/focus_bloc.dart`
- `lib/app.dart`
- `ios/TodoWidget/SharedDataManager.swift`
- `ios/TodoWidget/TodoWidgetView.swift`
- `android/app/src/main/kotlin/.../widget/SharedDataHelper.kt`
- `android/app/src/main/kotlin/.../widget/TodoWidgetProvider.kt`
- `android/app/src/main/res/layout/todo_widget.xml`

## Dependencies
- #021 Pomodoro Timer
- #027 Widget Sprint Progress

## Verification
- [x] `fvm flutter analyze lib/` - No issues
- [x] iOS build successful
- [x] Android build successful

## Bug Fixes During Implementation
1. **Hero tag conflict**: Multiple FABs in IndexedStack caused hero animation errors - fixed by adding unique `heroTag` to each FAB
2. **BLoC emit after handler**: HabitBloc stream subscription called emit after handler - fixed by using internal `HabitsStreamUpdated` event