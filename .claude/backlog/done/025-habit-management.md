# #025: Habit Management UI

**Priority**: P2 | **Size**: M | **Epic**: Habit Tracking

## User Story
As a user, I want to create, edit, and archive habits so I can manage my recurring behaviors.

## Acceptance Criteria
- [ ] Habits list page showing all active habits
- [ ] Add habit dialog/sheet
- [ ] Edit habit page
- [ ] Archive habit (with confirmation)
- [ ] View archived habits option

## BLoC

```dart
// State
class HabitState extends Equatable {
  final List<Habit> habits;
  final Map<String, int> weeklyProgress;  // habitId -> completions this week
  final HabitStatus status;  // loading, loaded, error
  final String? errorMessage;
}

// Events
HabitsLoaded
HabitCreated({required String title, required int weeklyTarget, String? description})
HabitUpdated(Habit habit)
HabitArchived(String habitId)
HabitCompleted(String habitId, {String? note})
HabitCompletionUndone(String completionId)
```

## UI Components

### Habits List Page
```
┌─────────────────────────────────┐
│ Habits                    [+]   │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ 🏃 Exercise                 │ │
│ │ ●●●○ 3 of 4 this week      │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 📚 Read 30 minutes         │ │
│ │ ●●●●●○○ 5 of 7 this week   │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 🧘 Meditate                 │ │
│ │ ●●○○○ 2 of 5 this week     │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

### Add Habit Sheet
```
┌─────────────────────────────────┐
│ New Habit                       │
├─────────────────────────────────┤
│ Title: [________________]       │
│ Description: [__________]       │
│ Weekly Target: [3] times        │
│                                 │
│        [Cancel]  [Create]       │
└─────────────────────────────────┘
```

## Technical Tasks
- [ ] Create `lib/presentation/bloc/habit/habit_event.dart`
- [ ] Create `lib/presentation/bloc/habit/habit_state.dart`
- [ ] Create `lib/presentation/bloc/habit/habit_bloc.dart`
- [ ] Create `lib/presentation/pages/habits_page.dart`
- [ ] Create `lib/presentation/widgets/add_habit_sheet.dart`
- [ ] Create `lib/presentation/pages/habit_edit_page.dart`
- [ ] Add `/habits` route to app router
- [ ] Add navigation from home page

## Files
- `lib/presentation/bloc/habit/habit_event.dart` (new)
- `lib/presentation/bloc/habit/habit_state.dart` (new)
- `lib/presentation/bloc/habit/habit_bloc.dart` (new)
- `lib/presentation/pages/habits_page.dart` (new)
- `lib/presentation/widgets/add_habit_sheet.dart` (new)
- `lib/presentation/pages/habit_edit_page.dart` (new)
- `lib/app.dart` (modify - add routes)

## Dependencies
- #024 Habit Entity

## Notes
- Weekly target slider or stepper (1-7)
- Tap habit card to quick-complete
- Long-press for edit/archive options
