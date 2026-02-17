# #017: Archive vs Delete

**Priority**: P1 | **Size**: M

## User Story
As a user, I want to archive completed todos instead of deleting them so I can review my history.

## Acceptance Criteria
- [ ] "Archive" action available (swipe, menu, or button)
- [ ] Archived todos hidden from main list
- [ ] "Archived" page accessible from settings/menu
- [ ] Restore archived todos to main list
- [ ] Permanent delete only from archive view
- [ ] Badge showing archive count in menu

## Technical Tasks

### Data Layer
- [ ] Add `isArchived` boolean field to Todo entity
- [ ] Add `archivedAt` DateTime field
- [ ] Database migration (schema v2)
- [ ] Update queries to filter out archived by default
- [ ] Add `getArchivedTodos()` query

### Domain Layer
- [ ] Add `ArchiveTodo` use case
- [ ] Add `RestoreTodo` use case
- [ ] Add `PermanentlyDeleteTodo` use case

### Presentation Layer
- [ ] Add archive events to BLoC
- [ ] Create `ArchivePage` with list of archived todos
- [ ] Add archive button to detail page
- [ ] Change swipe-left to archive (instead of delete)
- [ ] Add "View Archive" menu item
- [ ] Show "Permanently Delete" in archive view

## Schema Migration

```dart
@override
int get schemaVersion => 2;

@override
MigrationStrategy get migration => MigrationStrategy(
  onUpgrade: (migrator, from, to) async {
    if (from < 2) {
      await migrator.addColumn(todos, todos.isArchived);
      await migrator.addColumn(todos, todos.archivedAt);
    }
  },
);
```

## Files
- `lib/domain/entities/todo.dart`
- `lib/data/models/todo_model.dart`
- `lib/data/datasources/local/database.dart`
- `lib/domain/usecases/archive_todo.dart` (new)
- `lib/domain/usecases/restore_todo.dart` (new)
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`
- `lib/presentation/pages/archive_page.dart` (new)
- `lib/presentation/pages/home_page.dart`
- `lib/presentation/pages/settings_page.dart`

## UI Flow

### Main List
- Swipe left → Archive (yellow background, box icon)
- Item disappears with "Archived" snackbar + Undo

### Archive Page
```
┌─────────────────────────────────────┐
│ [←] Archive                    [🗑️] │  ← Clear All
├─────────────────────────────────────┤
│ ☑ Old task 1         [Restore] [×] │
│   Archived 3 days ago               │
├─────────────────────────────────────┤
│ ☑ Old task 2         [Restore] [×] │
│   Archived 1 week ago               │
└─────────────────────────────────────┘
```

## Notes
- Archived todos don't sync to native widgets
- Archive count shown in settings: "Archive (12)"
- Consider auto-archive setting: "Archive completed after X days"
- Undo archive works same as undo delete (5 second window)
