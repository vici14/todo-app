# #012: Subtasks/Checklist

**Priority**: P0 | **Size**: L

## User Story
As a user, I want to break down a todo into smaller subtasks so I can track progress on complex tasks.

## Acceptance Criteria
- [ ] Add subtasks to any todo
- [ ] Toggle individual subtask completion
- [ ] Show progress (2/5 completed) on parent todo
- [ ] Subtasks visible in detail page
- [ ] Collapsed preview in list view (e.g., "3 subtasks")
- [ ] Reorder subtasks via drag

## Technical Tasks

### Domain Layer
- [ ] Create `Subtask` entity with id, title, isCompleted, sortOrder
- [ ] Add `List<Subtask> subtasks` to `Todo` entity
- [ ] Create `SubtaskRepository` interface
- [ ] Create use cases: AddSubtask, ToggleSubtask, DeleteSubtask, ReorderSubtasks

### Data Layer
- [ ] Add `Subtasks` table in Drift database
- [ ] Create `SubtaskModel` with Freezed
- [ ] Implement `SubtaskRepositoryImpl`
- [ ] Database migration to schema v2

### Presentation Layer
- [ ] Add subtask events to TodoBloc
- [ ] Create `SubtaskList` widget with add/toggle/delete/reorder
- [ ] Update `TodoDetailPage` with subtask section
- [ ] Show subtask progress indicator in list item
- [ ] Add subtask count to list item subtitle

## Schema

```sql
CREATE TABLE subtasks (
  id TEXT PRIMARY KEY,
  todo_id TEXT NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  is_completed INTEGER DEFAULT 0,
  sort_order INTEGER DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX idx_subtasks_todo ON subtasks(todo_id);
```

## Files
- `lib/domain/entities/subtask.dart` (new)
- `lib/domain/repositories/subtask_repository.dart` (new)
- `lib/domain/usecases/subtask_usecases.dart` (new)
- `lib/data/models/subtask_model.dart` (new)
- `lib/data/datasources/local/database.dart` (modify)
- `lib/data/repositories/subtask_repository_impl.dart` (new)
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`
- `lib/presentation/widgets/subtask_list.dart` (new)
- `lib/presentation/pages/todo_detail_page.dart`
- `lib/presentation/pages/home_page.dart`

## UI Mockup

```
┌─────────────────────────────────────┐
│ ☐ Buy groceries                     │
│   ├─ ☑ Milk                         │
│   ├─ ☑ Bread                        │
│   ├─ ☐ Eggs                         │
│   └─ ☐ Butter                       │
│   Progress: 2/4 ████░░░░            │
└─────────────────────────────────────┘
```

## Notes
- Subtasks are only editable in detail view
- List view shows compact progress indicator
- Cascade delete subtasks when parent todo deleted
- Completing all subtasks does NOT auto-complete parent
