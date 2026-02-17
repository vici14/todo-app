# #026: Weekly Habit Targets UI

**Priority**: P2 | **Size**: S | **Epic**: Habit Tracking

## User Story
As a user, I want to see my weekly habit progress so I know which habits need attention.

## Acceptance Criteria
- [ ] Visual progress indicator for each habit (dots or bar)
- [ ] Color coding: green (on track), yellow (behind), red (critical)
- [ ] Tap to complete habit
- [ ] Undo last completion
- [ ] Week resets on Monday

## UI Design

### Habit Card with Progress
```
┌─────────────────────────────────┐
│ 🏃 Exercise                     │
│ ●●●○ 3 of 4 this week          │
│ ═══════════░░░  75%            │
│           [✓ Complete]          │
└─────────────────────────────────┘
```

### Progress States

| State | Condition | Color |
|-------|-----------|-------|
| On Track | completed >= (target * dayOfWeek / 7) | Green |
| Behind | completed < (target * dayOfWeek / 7) | Yellow |
| Critical | completed = 0 and dayOfWeek > 2 | Red |

### Week Overview
```
┌─────────────────────────────────┐
│ Exercise · 4x per week          │
├─────────────────────────────────┤
│ Mon  Tue  Wed  Thu  Fri  Sat Sun│
│  ●    ●    ●    ○    ○    ○   ○ │
│ ✓    ✓    ✓                     │
└─────────────────────────────────┘
```

## Technical Tasks
- [ ] Create `lib/presentation/widgets/habit_progress.dart`
- [ ] Add weekly progress calculation to HabitBloc
- [ ] Implement tap-to-complete on habit cards
- [ ] Add undo snackbar for completions
- [ ] Add week day indicators

## Files
- `lib/presentation/widgets/habit_progress.dart` (new)
- `lib/presentation/pages/habits_page.dart` (modify)
- `lib/presentation/bloc/habit/habit_bloc.dart` (modify)

## Dependencies
- #024 Habit Entity
- #025 Habit Management

## Notes
- Use ISO 8601 week (Monday start)
- Progress dots more intuitive than percentage
- Consider celebration animation when target met
