# #029: Velocity Tracking

**Priority**: P3 | **Size**: M | **Epic**: Analytics

## User Story
As a user, I want to track my estimation accuracy so I can improve my planning over time.

## Acceptance Criteria
- [ ] Track actual pomodoros spent per todo
- [ ] Compare estimated vs actual
- [ ] Calculate velocity ratio (actual / estimated)
- [ ] Show velocity trend over time
- [ ] Handle todos with no estimate

## Data Model

```dart
// Extend FocusSession to track todo association
class TodoVelocity {
  final String todoId;
  final String todoTitle;
  final int estimatedPomodoros;
  final int actualPomodoros;
  final DateTime completedAt;

  double get velocity => estimatedPomodoros > 0
      ? actualPomodoros / estimatedPomodoros
      : 1.0;
}
```

## Repository Additions

```dart
abstract class FocusRepository {
  // ... existing methods

  // Velocity tracking
  Future<List<TodoVelocity>> getVelocityData({
    required DateTime from,
    required DateTime to,
  });

  Future<double> getAverageVelocity({
    required DateTime from,
    required DateTime to,
  });
}
```

## UI Design

### Velocity Summary
```
┌─────────────────────────────────┐
│ Estimation Accuracy             │
├─────────────────────────────────┤
│ Average: 1.2x (20% over)        │
│                                 │
│ Trend: Improving 📈             │
│ Last 4 weeks: 1.5 → 1.3 → 1.2   │
└─────────────────────────────────┘
```

### Velocity by Todo
```
┌─────────────────────────────────┐
│ Recent Completions              │
├─────────────────────────────────┤
│ Build auth      Est: 3  Act: 4  │
│ Fix bug         Est: 1  Act: 1  │
│ Write tests     Est: 2  Act: 3  │
└─────────────────────────────────┘
```

## Technical Tasks
- [ ] Add `actualPomodoros` tracking to completed todos
- [ ] Create velocity calculation queries
- [ ] Add to FocusRepository interface
- [ ] Implement velocity queries in FocusRepositoryImpl
- [ ] Create velocity display widget

## Files
- `lib/domain/repositories/focus_repository.dart` (modify)
- `lib/data/repositories/focus_repository_impl.dart` (modify)
- `lib/presentation/widgets/velocity_chart.dart` (new)

## Dependencies
- #020 FocusSession Entity
- #022 Todo Estimates

## Notes
- Velocity > 1 means underestimating
- Velocity < 1 means overestimating
- Consider showing by task type/category
- Exclude todos with 0 estimate from calculations
