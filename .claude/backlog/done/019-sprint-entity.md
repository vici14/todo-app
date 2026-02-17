# #019: Sprint Entity and Repository

**Priority**: P1 | **Size**: S | **Epic**: Focus System

## User Story
As a user, I want weekly sprint cycles so I can set and track my pomodoro goals for each week.

## Acceptance Criteria
- [ ] Sprint entity with id, weekStart, targetPomodoros, createdAt, updatedAt
- [ ] Sprint starts on Monday 00:00
- [ ] Default target is 20 pomodoros per week
- [ ] Auto-create sprint for current week if none exists
- [ ] Repository interface with CRUD operations

## Domain Entity

```dart
class Sprint extends Equatable {
  final String id;
  final DateTime weekStart;        // Monday 00:00
  final int targetPomodoros;       // Weekly goal (default: 20)
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isCurrentWeek => ...;
  DateTime get weekEnd => weekStart.add(Duration(days: 7));
}
```

## Database Schema

```sql
CREATE TABLE sprints (
  id TEXT PRIMARY KEY,
  week_start DATETIME NOT NULL,
  target_pomodoros INTEGER DEFAULT 20,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL
);
```

## Technical Tasks
- [ ] Create `lib/domain/entities/sprint.dart`
- [ ] Add `Sprints` table to `lib/data/datasources/local/database.dart`
- [ ] Add migration from schema v2 to v3
- [ ] Add sprint CRUD operations to database
- [ ] Run `fvm dart run build_runner build --delete-conflicting-outputs`

## Files
- `lib/domain/entities/sprint.dart` (new)
- `lib/data/datasources/local/database.dart` (modify)

## Dependencies
- None (foundation for Focus System)

## Notes
- Week calculation should use Monday as start (ISO 8601)
- Consider timezone handling for weekStart