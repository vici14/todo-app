# #031: Weekly Review Screen

**Priority**: P3 | **Size**: M | **Epic**: Analytics

## User Story
As a user, I want a weekly review summary so I can reflect on my productivity and plan the next week.

## Acceptance Criteria
- [ ] Summary of completed pomodoros vs target
- [ ] Completed todos list
- [ ] Habit completion summary
- [ ] Velocity insights
- [ ] Next week goal setting

## Weekly Review Flow

```
┌─────────────────────────────────────────┐
│ Week in Review: Jan 15-21              │
├─────────────────────────────────────────┤
│                                         │
│ 🎯 Sprint Goal                          │
│ ┌─────────────────────────────────────┐ │
│ │   ████████████████░░░░░  80%        │ │
│ │   16 of 20 pomodoros completed      │ │
│ │   🏆 Better than last week (+3)     │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ✅ Completed Todos (12)                 │
│ ┌─────────────────────────────────────┐ │
│ │ • Build authentication   4🍅        │ │
│ │ • Fix checkout bug       2🍅        │ │
│ │ • Write documentation    3🍅        │ │
│ │ • Review PRs             2🍅        │ │
│ │ ... and 8 more                      │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ 🔄 Habits                               │
│ ┌─────────────────────────────────────┐ │
│ │ Exercise      ●●●●○ 4/5 ✓          │ │
│ │ Read          ●●●●●●○ 6/7 ✓        │ │
│ │ Meditate      ●●○○○ 2/5 ✗          │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ 📊 Insights                             │
│ ┌─────────────────────────────────────┐ │
│ │ • Peak productivity: Tue & Thu      │ │
│ │ • Best focus hours: 9am-11am        │ │
│ │ • Estimation accuracy: 1.1x         │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ 🎯 Next Week                            │
│ ┌─────────────────────────────────────┐ │
│ │ Target: [20] pomodoros              │ │
│ │ [Keep same] [Increase] [Decrease]   │ │
│ └─────────────────────────────────────┘ │
│                                         │
│           [Done]                        │
└─────────────────────────────────────────┘
```

## Data Requirements

```dart
class WeeklyReview {
  final Sprint sprint;
  final int completedPomodoros;
  final int targetPomodoros;
  final List<Todo> completedTodos;
  final Map<Habit, int> habitCompletions;
  final double velocityAverage;
  final int? peakDay;  // day of week
  final int? peakHour;
  final int previousWeekPomodoros;
}
```

## Technical Tasks
- [ ] Create `lib/domain/entities/weekly_review.dart`
- [ ] Add weekly review data aggregation to repository
- [ ] Create `lib/presentation/pages/weekly_review_page.dart`
- [ ] Create review widgets (summary, todos, habits, insights)
- [ ] Add prompt to show review on Monday
- [ ] Add next week goal setting

## Trigger Logic

Show review prompt when:
- It's Monday and user opens app
- Previous week's sprint has data
- User hasn't dismissed this week's review

## Files
- `lib/domain/entities/weekly_review.dart` (new)
- `lib/domain/repositories/focus_repository.dart` (modify)
- `lib/data/repositories/focus_repository_impl.dart` (modify)
- `lib/presentation/pages/weekly_review_page.dart` (new)
- `lib/presentation/widgets/review_summary.dart` (new)
- `lib/app.dart` (modify - add route)

## Dependencies
- #019 Sprint Entity
- #020 FocusSession Entity
- #024 Habit Entity
- #029 Velocity Tracking
- #030 Focus Analytics

## Notes
- Store "dismissed" flag in SharedPreferences
- Consider notifications for weekly review
- Allow accessing past reviews from analytics
- Export review as image for sharing
