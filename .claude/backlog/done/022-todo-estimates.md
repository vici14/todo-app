# #022: Todo Pomodoro Estimates

**Priority**: P1 | **Size**: S | **Epic**: Focus System

## User Story
As a user, I want to estimate how many pomodoros a todo will take so I can plan my work better.

## Acceptance Criteria
- [ ] Add `estimatedPomodoros` field to Todo entity (default: 0)
- [ ] Show estimate input on add/edit todo screens
- [ ] Display estimate on todo list items
- [ ] Track actual vs estimated in analytics

## Domain Changes

```dart
class Todo extends Equatable {
  // ... existing fields
  final int estimatedPomodoros;  // NEW

  const Todo({
    // ... existing params
    this.estimatedPomodoros = 0,
  });
}
```

## Database Migration

```sql
-- Migration v2 -> v3
ALTER TABLE todos ADD COLUMN estimated_pomodoros INTEGER DEFAULT 0;
```

## UI Changes

### Add/Edit Todo
```
┌─────────────────────────────────┐
│ Title: [________________]       │
│ Description: [__________]       │
│ Due Date: [__/__/____]          │
│ Priority: 🔴 🟡 🟢               │
│ Estimated: [_] 🍅                │  <- NEW
└─────────────────────────────────┘
```

### Todo List Item
```
┌─────────────────────────────────┐
│ ○ Build authentication feature  │
│   Due: Tomorrow · 3🍅           │  <- Show estimate
└─────────────────────────────────┘
```

## Technical Tasks
- [ ] Add `estimatedPomodoros` to `lib/domain/entities/todo.dart`
- [ ] Update `copyWith` and `props`
- [ ] Add column to Drift `Todos` table
- [ ] Add migration in database
- [ ] Update add/edit todo forms
- [ ] Update todo list item display

## Files
- `lib/domain/entities/todo.dart` (modify)
- `lib/data/datasources/local/database.dart` (modify)
- `lib/presentation/widgets/add_todo_sheet.dart` (modify)
- `lib/presentation/pages/todo_edit_page.dart` (modify)
- `lib/presentation/pages/home_page.dart` (modify - list item)

## Dependencies
- None (can be done independently)

## Notes
- 0 means "no estimate" (don't show tomato icon)
- Common estimates: 1, 2, 3, 4, 8 pomodoros
- Consider quick-select buttons instead of number input
