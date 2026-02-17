# #028: Widget Quick Start Timer

**Priority**: P2 | **Size**: M | **Epic**: Native Widget Updates

## User Story
As a user, I want to start a focus session from my widget so I can begin working without opening the app.

## Acceptance Criteria
- [ ] Quick start button on widget
- [ ] Deep link to open focus timer
- [ ] Option to start on specific todo
- [ ] Show active session state on widget
- [ ] Stop/pause controls (if active)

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

## iOS Implementation

```swift
// Widget button action
Link(destination: URL(string: "todoapp://focus/start")!) {
    Label("Start Focus", systemImage: "play.circle.fill")
}
```

## Android Implementation

```kotlin
// PendingIntent for button
val intent = Intent(Intent.ACTION_VIEW, Uri.parse("todoapp://focus/start"))
val pendingIntent = PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_IMMUTABLE)
views.setOnClickPendingIntent(R.id.startButton, pendingIntent)
```

## Technical Tasks
- [ ] Add focus deep links to `lib/core/platform/deep_link_handler.dart`
- [ ] Update `lib/app.dart` to handle focus routes
- [ ] Add quick start button to iOS widget
- [ ] Add quick start button to Android widget
- [ ] Show active session in widget data
- [ ] Handle pause/stop deep links

## Files
- `lib/core/platform/deep_link_handler.dart` (modify)
- `lib/app.dart` (modify)
- `lib/data/datasources/local/shared_storage.dart` (modify)
- `ios/TodoWidget/TodoWidget.swift` (modify)
- `android/.../widget/TodoWidgetProvider.kt` (modify)

## Dependencies
- #021 Pomodoro Timer
- #027 Widget Sprint Progress

## Notes
- Deep link handler needs to dispatch BLoC events
- Consider notification permission for timer completion
- Widget refresh after session state changes
