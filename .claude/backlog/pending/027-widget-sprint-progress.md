# #027: Native Widget Sprint Progress

**Priority**: P2 | **Size**: M | **Epic**: Native Widget Updates

## User Story
As a user, I want to see my sprint progress on my home screen widget so I can stay motivated.

## Acceptance Criteria
- [ ] iOS widget shows sprint progress ring
- [ ] Android widget shows sprint progress bar
- [ ] Display completed/target pomodoros
- [ ] Update when session completes
- [ ] Handle no-sprint state gracefully

## Widget Bridge Extension

Update `SharedWidgetStorage._buildWidgetData()`:

```dart
{
  'version': 2,
  'lastUpdated': '...',
  'todos': [...],
  'stats': {...},
  // NEW
  'sprint': {
    'weekStart': '2024-01-15T00:00:00Z',
    'targetPomodoros': 20,
    'completedPomodoros': 12,
    'progressPercent': 60
  },
  'activeSession': {
    'todoTitle': 'Build feature',
    'type': 'work',
    'remainingSeconds': 1200
  }
}
```

## iOS WidgetKit Design

```swift
// Medium widget with progress ring
struct SprintProgressView: View {
    let progress: SprintProgress

    var body: some View {
        HStack {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: progress.progressPercent / 100)
                    .stroke(Color.red, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(progress.completedPomodoros)")
                    .font(.title2.bold())
            }
            .frame(width: 60, height: 60)

            VStack(alignment: .leading) {
                Text("This Week")
                    .font(.caption)
                Text("\(progress.completedPomodoros) of \(progress.targetPomodoros) 🍅")
                    .font(.headline)
            }
        }
    }
}
```

## Android AppWidget Design

```xml
<!-- Sprint progress layout -->
<LinearLayout android:orientation="horizontal">
    <ProgressBar
        style="?android:attr/progressBarStyleHorizontal"
        android:progress="60"
        android:max="100" />
    <TextView android:text="12/20 🍅" />
</LinearLayout>
```

## Technical Tasks
- [ ] Update `lib/data/datasources/local/shared_storage.dart` with sprint data
- [ ] Update `ios/TodoWidget/TodoWidget.swift` with sprint progress view
- [ ] Update `ios/TodoWidget/SharedDataManager.swift` to parse sprint
- [ ] Update `android/.../widget/TodoWidgetProvider.kt` with sprint layout
- [ ] Test widget updates after session completion

## Files
- `lib/data/datasources/local/shared_storage.dart` (modify)
- `ios/TodoWidget/TodoWidget.swift` (modify)
- `ios/TodoWidget/SharedDataManager.swift` (modify)
- `android/.../widget/TodoWidgetProvider.kt` (modify)

## Dependencies
- #019 Sprint Entity
- #020 FocusSession Entity
- #021 Pomodoro Timer

## Notes
- Widget data version bumped to 2
- Handle missing sprint gracefully (show "Start a sprint")
- Consider showing today's pomodoros vs weekly
