# #030: Focus Analytics Dashboard

**Priority**: P3 | **Size**: L | **Epic**: Analytics

## User Story
As a user, I want to see analytics about my focus patterns so I can understand and improve my productivity.

## Acceptance Criteria
- [ ] Completion heatmap (GitHub-style)
- [ ] Hourly distribution chart
- [ ] Daily/weekly/monthly views
- [ ] Export data option
- [ ] Streaks and records

## Analytics Page

```
┌─────────────────────────────────────────┐
│ Focus Analytics                         │
├─────────────────────────────────────────┤
│                                         │
│ Completion Heatmap                      │
│ ┌─────────────────────────────────────┐ │
│ │ Jan Feb Mar Apr May Jun Jul Aug     │ │
│ │ ░░█░░██░░███░░██░░███░░██░░███░░   │ │
│ │ ░█░░░██░░███░░██░░███░░██░░███░░   │ │
│ │ ░░░░░██░░███░░██░░███░░██░░░░░░░   │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ When Do You Focus Best?                 │
│ ┌─────────────────────────────────────┐ │
│ │     ██                              │ │
│ │    ████  ██                         │ │
│ │   ██████████  ██                    │ │
│ │  ████████████████  ██               │ │
│ │ 6  8  10  12  14  16  18  20       │ │
│ └─────────────────────────────────────┘ │
│ Peak hours: 9am-11am, 2pm-4pm          │
│                                         │
│ Stats                                   │
│ ┌───────────┬───────────┬───────────┐  │
│ │ This Week │ This Month│ All Time  │  │
│ │  12 🍅    │   48 🍅   │  342 🍅   │  │
│ │  5h focus │  20h focus│ 142h focus│  │
│ └───────────┴───────────┴───────────┘  │
│                                         │
│ 🔥 Current Streak: 5 days              │
│ 🏆 Best Streak: 14 days                │
└─────────────────────────────────────────┘
```

## Repository Additions

```dart
abstract class FocusRepository {
  // ... existing methods

  // Analytics
  Future<Map<DateTime, int>> getCompletionHeatmap({
    required DateTime from,
    required DateTime to,
  });

  Future<Map<int, int>> getHourlyDistribution(Sprint sprint);

  Future<int> getCurrentStreak();

  Future<int> getBestStreak();

  Future<Map<String, int>> getStats({
    required DateTime from,
    required DateTime to,
  });
}
```

## Technical Tasks
- [ ] Implement heatmap query (group by date)
- [ ] Implement hourly distribution query
- [ ] Calculate streaks from session data
- [ ] Create `lib/presentation/pages/analytics_page.dart`
- [ ] Create `lib/presentation/widgets/heatmap.dart`
- [ ] Create `lib/presentation/widgets/hourly_chart.dart`
- [ ] Add `/analytics` route

## Chart Libraries

Consider using:
- `fl_chart` - flexible charting
- `syncfusion_flutter_charts` - more features, licensing
- Custom `CustomPaint` for heatmap

## Files
- `lib/domain/repositories/focus_repository.dart` (modify)
- `lib/data/repositories/focus_repository_impl.dart` (modify)
- `lib/presentation/pages/analytics_page.dart` (new)
- `lib/presentation/widgets/heatmap.dart` (new)
- `lib/presentation/widgets/hourly_chart.dart` (new)
- `lib/app.dart` (modify - add route)

## Dependencies
- #019 Sprint Entity
- #020 FocusSession Entity
- #021 Pomodoro Timer

## Notes
- Heatmap shows intensity by color (light to dark)
- Hourly chart helps identify productive hours
- Consider data retention policy (how far back?)
- Export as CSV or share image
