# #020: FocusSession Entity and Repository

**Priority**: P1 | **Size**: M | **Epic**: Focus System

## User Story
As a user, I want to track my focus sessions so I can measure how much time I spend on deep work.

## Acceptance Criteria
- [ ] FocusSession entity with work/break types
- [ ] Sessions can be linked to a todo (optional)
- [ ] Track start time, end time, and session type
- [ ] Repository interface for session management
- [ ] Stream to watch active session

## Domain Entity

```dart
enum FocusSessionType { work, shortBreak, longBreak }

class FocusSession extends Equatable {
  final String id;
  final String? todoId;            // Nullable for free focus
  final DateTime startedAt;
  final DateTime? endedAt;
  final FocusSessionType type;
  final DateTime createdAt;

  Duration? get duration => endedAt?.difference(startedAt);
  bool get isActive => endedAt == null;
}
```

## Database Schema

```sql
CREATE TABLE focus_sessions (
  id TEXT PRIMARY KEY,
  todo_id TEXT REFERENCES todos(id) ON DELETE SET NULL,
  started_at DATETIME NOT NULL,
  ended_at DATETIME,
  type INTEGER NOT NULL,
  created_at DATETIME NOT NULL
);
CREATE INDEX idx_sessions_todo ON focus_sessions(todo_id);
CREATE INDEX idx_sessions_started ON focus_sessions(started_at);
```

## Repository Interface

```dart
abstract class FocusRepository {
  // Sprint
  Future<Sprint?> getCurrentSprint();
  Future<Sprint> createSprint({required int targetPomodoros});
  Stream<Sprint?> watchCurrentSprint();

  // Sessions
  Future<FocusSession> startSession({String? todoId, required FocusSessionType type});
  Future<void> endSession(String id);
  Future<void> cancelSession(String id);
  Stream<FocusSession?> watchActiveSession();

  // Analytics
  Future<int> getCompletedPomodorosForSprint(Sprint sprint);
  Future<Map<DateTime, int>> getCompletionHeatmap({required DateTime from, required DateTime to});
  Future<Map<int, int>> getHourlyDistribution(Sprint sprint);
}
```

## Technical Tasks
- [ ] Create `lib/domain/entities/focus_session.dart`
- [ ] Add `FocusSessions` table to database
- [ ] Create `lib/domain/repositories/focus_repository.dart`
- [ ] Implement `lib/data/repositories/focus_repository_impl.dart`
- [ ] Register in DI container

## Files
- `lib/domain/entities/focus_session.dart` (new)
- `lib/domain/repositories/focus_repository.dart` (new)
- `lib/data/repositories/focus_repository_impl.dart` (new)
- `lib/data/datasources/local/database.dart` (modify)
- `lib/core/di/injection.dart` (modify)

## Dependencies
- #019 Sprint Entity (for repository interface)
