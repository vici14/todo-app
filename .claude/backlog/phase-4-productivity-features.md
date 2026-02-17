# Phase 4 Backlog: Productivity Features Expansion

## Sprint Goal
Enable users to work in focused sprints with pomodoro technique, track habits, and analyze productivity patterns.

## Current State (Phase 4b Complete)

### Phase 3 (Complete)
- ✅ Subtasks/checklist
- ✅ Due date with time picker
- ✅ Duplicate todo
- ✅ Archive vs Delete
- ✅ Quick actions menu
- ⬜ Natural language input (#014 - deferred)
- ⬜ Keyboard shortcuts (#015 - deferred)

### Phase 4 Progress
- ✅ Sprint Entity (#019)
- ✅ FocusSession Entity (#020)
- ✅ Pomodoro Timer (#021)
- ✅ Todo Estimates (#022)
- ✅ Sprint Progress (#023)
- ✅ Habit Entity (#024)
- ✅ Widget Sprint Progress (#027)
- ✅ Habit Management (#025)
- ✅ Weekly Targets (#026)
- ⬜ Widget Quick Start (#028)
- ⬜ Velocity Tracking (#029)
- ⬜ Focus Analytics (#030)
- ⬜ Weekly Review (#031)

---

## Backlog Summary

| Ticket | Name | Priority | Size | Epic | Status |
|--------|------|----------|------|------|--------|
| #019 | Sprint Entity | P1 | S | Focus | ✅ Done |
| #020 | FocusSession Entity | P1 | M | Focus | ✅ Done |
| #021 | Pomodoro Timer | P1 | M | Focus | ✅ Done |
| #022 | Todo Estimates | P1 | S | Focus | ✅ Done |
| #023 | Sprint Progress | P1 | S | Focus | ✅ Done |
| #024 | Habit Entity | P2 | M | Habits | ✅ Done |
| #025 | Habit Management | P2 | M | Habits | ✅ Done |
| #026 | Weekly Targets | P2 | S | Habits | ✅ Done |
| #027 | Widget Sprint Progress | P2 | M | Widgets | ✅ Done |
| #028 | Widget Quick Start | P2 | M | Widgets | ⬜ Pending |
| #029 | Velocity Tracking | P3 | M | Analytics | ⬜ Pending |
| #030 | Focus Analytics | P3 | L | Analytics | ⬜ Pending |
| #031 | Weekly Review | P3 | M | Analytics | ⬜ Pending |

**Legend**: P1=Must have, P2=Should have, P3=Nice to have | S=Small, M=Medium, L=Large

---

## Epic Overview

### Epic 1: Focus System (P1)
Core pomodoro functionality with sprint tracking.

```
#019 Sprint → #020 FocusSession → #021 Pomodoro Timer → #023 Sprint Progress
                                        ↑
                    #022 Todo Estimates ─┘
```

### Epic 2: Habit Tracking (P2)
Weekly habit goals with completion tracking.

```
#024 Habit Entity → #025 Habit Management → #026 Weekly Targets
```

### Epic 3: Native Widget Updates (P2)
Extend home screen widgets with focus/habit data.

```
#027 Widget Sprint Progress → #028 Widget Quick Start
```

### Epic 4: Analytics (P3)
Productivity insights and weekly reviews.

```
#029 Velocity Tracking ─┐
#030 Focus Analytics ───┼→ #031 Weekly Review
```

---

## Suggested Sprint Plan

### Sprint 4a: Focus Foundation
1. **#019** Sprint Entity (S) - Weekly sprint container
2. **#020** FocusSession Entity (M) - Session tracking
3. **#022** Todo Estimates (S) - Add pomodoro estimates
4. **#021** Pomodoro Timer (M) - Timer UI and BLoC

### Sprint 4b: Habits & Progress
5. **#023** Sprint Progress (S) - Show progress in app
6. **#024** Habit Entity (M) - Habit and completion entities
7. **#025** Habit Management (M) - Habit CRUD UI

### Sprint 4c: Widgets & Targets
8. **#026** Weekly Targets (S) - Habit progress display
9. **#027** Widget Sprint Progress (M) - Native widget updates
10. **#028** Widget Quick Start (M) - Start timer from widget

### Sprint 4d: Analytics
11. **#029** Velocity Tracking (M) - Estimation accuracy
12. **#030** Focus Analytics (L) - Charts and heatmap
13. **#031** Weekly Review (M) - Weekly summary screen

---

## Architecture Changes

### New Entities
| Entity | Purpose |
|--------|---------|
| `Sprint` | Weekly goal container (target pomodoros) |
| `FocusSession` | Individual work/break session |
| `Habit` | Recurring behavior definition |
| `HabitCompletion` | Record of habit completion |

### Database Schema (v3)
```sql
-- Todo extension
ALTER TABLE todos ADD COLUMN estimated_pomodoros INTEGER DEFAULT 0;

-- New tables
CREATE TABLE sprints (...);
CREATE TABLE focus_sessions (...);
CREATE TABLE habits (...);
CREATE TABLE habit_completions (...);
```

### New BLoCs
| BLoC | Responsibility |
|------|----------------|
| `FocusBloc` | Timer state, session management, sprint tracking |
| `HabitBloc` | Habit CRUD, completion tracking, weekly progress |

### Widget Bridge Extension
```dart
{
  'version': 2,
  'todos': [...],
  'stats': {...},
  'sprint': { 'weekStart': '...', 'targetPomodoros': 20, 'completedPomodoros': 12 },
  'habits': [{ 'id': '...', 'title': '...', 'target': 4, 'completed': 2 }],
  'activeSession': { 'todoTitle': '...', 'type': 'work', 'remainingSeconds': 1200 }
}
```

---

## Key Technical Considerations

### Timer Implementation
Use `Stream.periodic` for timer ticks:
```dart
_timer = Stream.periodic(const Duration(seconds: 1), (x) => x)
    .listen((_) => add(FocusTimerTicked()));
```

### Week Calculation
Use ISO 8601 week (Monday start):
```dart
DateTime getWeekStart(DateTime date) {
  final weekday = date.weekday; // 1 = Monday
  return DateTime(date.year, date.month, date.day)
      .subtract(Duration(days: weekday - 1));
}
```

### Session Completion Flow
```
Start Session → Timer Running → Timer Complete
                     ↓                ↓
               User Pauses    Auto-suggest Break
                     ↓                ↓
               User Resumes   Start Break Session
```

---

## Verification

1. `fvm flutter analyze lib/` - No errors
2. Sprint: Create sprint, verify persists across app restart
3. Timer: Start 25-min session, verify countdown and completion
4. Break: After 4 pomodoros, verify long break suggested
5. Habits: Create habit with target 4, complete 3 times, verify progress
6. Widget: Verify sprint progress shows on home screen widget
7. Analytics: Complete several sessions, verify charts render

---

## Files Summary

### New Files
| File | Purpose |
|------|---------|
| `lib/domain/entities/sprint.dart` | Sprint entity |
| `lib/domain/entities/focus_session.dart` | FocusSession entity |
| `lib/domain/entities/habit.dart` | Habit entity |
| `lib/domain/entities/habit_completion.dart` | HabitCompletion entity |
| `lib/domain/repositories/focus_repository.dart` | Focus repository interface |
| `lib/domain/repositories/habit_repository.dart` | Habit repository interface |
| `lib/data/repositories/focus_repository_impl.dart` | Focus repository impl |
| `lib/data/repositories/habit_repository_impl.dart` | Habit repository impl |
| `lib/presentation/bloc/focus/*.dart` | Focus BLoC files |
| `lib/presentation/bloc/habit/*.dart` | Habit BLoC files |
| `lib/presentation/pages/focus_timer_page.dart` | Timer UI |
| `lib/presentation/pages/habits_page.dart` | Habits list |
| `lib/presentation/pages/analytics_page.dart` | Analytics dashboard |
| `lib/presentation/widgets/sprint_progress.dart` | Sprint progress widget |
| `lib/presentation/widgets/habit_progress.dart` | Habit progress widget |
| `lib/presentation/widgets/heatmap.dart` | Completion heatmap |
| `lib/presentation/widgets/velocity_chart.dart` | Velocity chart |
| `lib/presentation/widgets/hourly_chart.dart` | Hourly distribution |

### Modified Files
| File | Changes |
|------|---------|
| `lib/domain/entities/todo.dart` | Add `estimatedPomodoros` |
| `lib/data/datasources/local/database.dart` | Add tables, migration v3 |
| `lib/data/datasources/local/shared_storage.dart` | Extend widget data |
| `lib/core/di/injection.dart` | Register new dependencies |
| `lib/app.dart` | Add new routes |
| `lib/core/platform/deep_link_handler.dart` | Add focus deep links |
