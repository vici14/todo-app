# #024: Habit and HabitCompletion Entities

**Priority**: P2 | **Size**: M | **Epic**: Habit Tracking

## User Story
As a user, I want to define habits with weekly targets so I can build consistent behaviors.

## Acceptance Criteria
- [ ] Habit entity with title, description, weeklyTarget, isArchived
- [ ] HabitCompletion entity to record each completion
- [ ] Repository interface for habit management
- [ ] Stream to watch habits list

## Domain Entities

### Habit
```dart
class Habit extends Equatable {
  final String id;
  final String title;
  final String? description;
  final int weeklyTarget;          // e.g., 4 times per week
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

### HabitCompletion
```dart
class HabitCompletion extends Equatable {
  final String id;
  final String habitId;
  final DateTime completedAt;
  final String? note;
}
```

## Database Schema

```sql
CREATE TABLE habits (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  weekly_target INTEGER DEFAULT 3,
  is_archived INTEGER DEFAULT 0,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL
);

CREATE TABLE habit_completions (
  id TEXT PRIMARY KEY,
  habit_id TEXT NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
  completed_at DATETIME NOT NULL,
  note TEXT
);
CREATE INDEX idx_completions_habit ON habit_completions(habit_id);
CREATE INDEX idx_completions_date ON habit_completions(completed_at);
```

## Repository Interface

```dart
abstract class HabitRepository {
  Future<List<Habit>> getHabits({bool includeArchived = false});
  Future<Habit> createHabit({required String title, required int weeklyTarget, String? description});
  Future<void> updateHabit(Habit habit);
  Future<void> archiveHabit(String id);
  Stream<List<Habit>> watchHabits();

  Future<HabitCompletion> completeHabit(String habitId, {String? note});
  Future<void> undoCompletion(String completionId);
  Future<int> getWeeklyCompletionCount(String habitId, DateTime weekStart);
  Future<List<HabitCompletion>> getCompletionsForHabit(String habitId, {DateTime? from, DateTime? to});
}
```

## Technical Tasks
- [ ] Create `lib/domain/entities/habit.dart`
- [ ] Create `lib/domain/entities/habit_completion.dart`
- [ ] Add `Habits` and `HabitCompletions` tables to database
- [ ] Create `lib/domain/repositories/habit_repository.dart`
- [ ] Implement `lib/data/repositories/habit_repository_impl.dart`
- [ ] Register in DI container
- [ ] Run build_runner

## Files
- `lib/domain/entities/habit.dart` (new)
- `lib/domain/entities/habit_completion.dart` (new)
- `lib/domain/repositories/habit_repository.dart` (new)
- `lib/data/repositories/habit_repository_impl.dart` (new)
- `lib/data/datasources/local/database.dart` (modify)
- `lib/core/di/injection.dart` (modify)

## Dependencies
- #019 Sprint Entity (shares database migration)

## Notes
- weeklyTarget default of 3 is a good starting point
- Archive instead of delete to preserve history
- CASCADE delete on completions when habit deleted
