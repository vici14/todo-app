# Phase 3 Backlog: Power User Features

## Sprint Goal
Enable power users to manage complex tasks with subtasks, precise scheduling, natural language input, and keyboard shortcuts.

## Current State (Phase 3 Complete)

### Phase 2 (Complete)
- ✅ Search, filter, sort todos
- ✅ Overdue/due date highlighting
- ✅ Grouped list (Pending/Completed)
- ✅ Swipe-to-complete and swipe-to-delete
- ✅ Undo delete with snackbar
- ✅ Empty state illustrations

### Phase 3 Progress
- ✅ #012 Subtasks/Checklist
- ✅ #013 Due date with time
- ✅ #016 Duplicate todo
- ✅ #017 Archive vs Delete
- ✅ #018 Quick actions menu
- ⬜ #014 Natural language input (deferred)
- ⬜ #015 Keyboard shortcuts (deferred)
- ⬜ #019 Todo templates (deferred)

---

## Backlog Summary

| Ticket | Name | Priority | Size | Status |
|--------|------|----------|------|--------|
| #012 | Subtasks/Checklist | P0 | L | ✅ Done |
| #013 | Due date with time | P0 | M | ✅ Done |
| #014 | Natural language input | P0 | L | ⬜ Deferred |
| #015 | Keyboard shortcuts | P1 | M | ⬜ Deferred |
| #016 | Duplicate todo | P1 | S | ✅ Done |
| #017 | Archive vs Delete | P1 | M | ✅ Done |
| #018 | Quick actions menu | P2 | S | ✅ Done |
| #019 | Todo templates | P2 | M | ⬜ Deferred |

**Legend**: P0=Must have, P1=Should have, P2=Nice to have | S=Small, M=Medium, L=Large

---

## Suggested Sprint Plan

### Sprint 3a: Task Enrichment
1. **#013** Due date with time (M) - Add time picker to due dates
2. **#012** Subtasks/Checklist (L) - Nested checklist items within todos
3. **#016** Duplicate todo (S) - Quick copy of existing todo

### Sprint 3b: Smart Input
4. **#014** Natural language input (L) - Parse "buy milk tomorrow 3pm"
5. **#015** Keyboard shortcuts (M) - Desktop/web power user features

### Sprint 3c: Organization
6. **#017** Archive vs Delete (M) - Soft delete with archive view
7. **#018** Quick actions menu (S) - Long-press context menu
8. **#019** Todo templates (M) - Save and reuse todo structures

---

## Ticket Details

### #012: Subtasks/Checklist
**Priority**: P0 | **Size**: L

**User Story**: As a user, I want to break down a todo into smaller subtasks so I can track progress on complex tasks.

**Acceptance Criteria**:
- [ ] Add subtasks to any todo
- [ ] Toggle individual subtask completion
- [ ] Show progress (2/5 completed) on parent todo
- [ ] Subtasks visible in detail page
- [ ] Collapsed preview in list view (e.g., "3 subtasks")
- [ ] Reorder subtasks via drag

**Technical Tasks**:
- [ ] Create `Subtask` entity with id, title, isCompleted, order
- [ ] Add `subtasks` table in Drift database (foreign key to todos)
- [ ] Create `SubtaskModel` with JSON serialization
- [ ] Add subtasks field to `Todo` entity
- [ ] Create `SubtaskRepository` and use cases
- [ ] Update TodoBloc with subtask events
- [ ] Create `SubtaskList` widget with add/toggle/delete
- [ ] Update detail page with subtask section
- [ ] Show subtask progress in list item

**Schema Change**:
```sql
CREATE TABLE subtasks (
  id TEXT PRIMARY KEY,
  todo_id TEXT NOT NULL REFERENCES todos(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  is_completed INTEGER DEFAULT 0,
  sort_order INTEGER DEFAULT 0,
  created_at INTEGER NOT NULL
);
```

**Files**:
- `lib/domain/entities/subtask.dart` (new)
- `lib/data/models/subtask_model.dart` (new)
- `lib/data/datasources/local/database.dart` (add table)
- `lib/presentation/widgets/subtask_list.dart` (new)
- `lib/presentation/pages/todo_detail_page.dart`

---

### #013: Due date with time
**Priority**: P0 | **Size**: M

**User Story**: As a user, I want to set a specific time for my due date so I can schedule tasks precisely.

**Acceptance Criteria**:
- [ ] Time picker after date selection
- [ ] Display time in list and detail views
- [ ] "Due at 3:00 PM" format
- [ ] Time is optional (date-only still works)
- [ ] Overdue calculation includes time

**Technical Tasks**:
- [ ] Update `_pickDueDate` to chain time picker
- [ ] Update date formatting to include time when set
- [ ] Adjust `isOverdue` logic to consider time
- [ ] Update native widgets to show time

**Files**:
- `lib/presentation/widgets/add_todo_sheet.dart`
- `lib/presentation/pages/todo_edit_page.dart`
- `lib/presentation/pages/home_page.dart`
- `lib/domain/entities/todo.dart`

---

### #014: Natural language input
**Priority**: P0 | **Size**: L | **Depends on**: #013

**User Story**: As a user, I want to type "buy milk tomorrow at 3pm !high" and have it parsed automatically.

**Acceptance Criteria**:
- [ ] Parse relative dates: today, tomorrow, next monday
- [ ] Parse times: 3pm, 15:00, noon
- [ ] Parse priority: !high, !med, !low, !1, !2, !3
- [ ] Preview parsed result before saving
- [ ] Remaining text becomes title
- [ ] Works in both add sheet and quick-add

**Supported Patterns**:
```
"buy milk tomorrow"           → title: "buy milk", due: tomorrow
"call mom at 3pm"             → title: "call mom", due: today 3pm
"meeting next monday 10am"    → title: "meeting", due: next monday 10am
"urgent report !high"         → title: "urgent report", priority: high
"buy groceries tomorrow !2"   → title: "buy groceries", due: tomorrow, priority: medium
```

**Technical Tasks**:
- [ ] Create `NaturalLanguageParser` service
- [ ] Parse date patterns (today, tomorrow, next X, in X days)
- [ ] Parse time patterns (Xpm, XX:XX, noon, midnight)
- [ ] Parse priority patterns (!high, !med, !low, !1-3)
- [ ] Create `ParsedTodoInput` result model
- [ ] Add preview widget showing parsed result
- [ ] Integrate with AddTodoSheet

**Files**:
- `lib/core/services/natural_language_parser.dart` (new)
- `lib/domain/value_objects/parsed_todo_input.dart` (new)
- `lib/presentation/widgets/add_todo_sheet.dart`
- `lib/presentation/widgets/parsed_input_preview.dart` (new)

---

### #015: Keyboard shortcuts
**Priority**: P1 | **Size**: M

**User Story**: As a desktop/web user, I want keyboard shortcuts to quickly add, navigate, and manage todos.

**Acceptance Criteria**:
- [ ] `Cmd/Ctrl + N`: New todo
- [ ] `Cmd/Ctrl + F`: Focus search
- [ ] `Cmd/Ctrl + ,`: Open settings
- [ ] `Enter` on selected: Open detail
- [ ] `Space` on selected: Toggle completion
- [ ] `Delete/Backspace`: Delete selected
- [ ] `↑/↓`: Navigate list
- [ ] `Escape`: Clear search/close dialogs

**Technical Tasks**:
- [ ] Create `KeyboardShortcuts` widget wrapper
- [ ] Use `Shortcuts` and `Actions` widgets
- [ ] Add `FocusableActionDetector` to list items
- [ ] Track selected item index in state
- [ ] Handle platform differences (Cmd vs Ctrl)

**Files**:
- `lib/presentation/widgets/keyboard_shortcuts.dart` (new)
- `lib/presentation/pages/home_page.dart`
- `lib/presentation/bloc/todo_state.dart` (add selectedIndex)

---

### #016: Duplicate todo
**Priority**: P1 | **Size**: S

**User Story**: As a user, I want to duplicate an existing todo to quickly create similar tasks.

**Acceptance Criteria**:
- [ ] "Duplicate" option in detail page
- [ ] Copies title, description, priority, subtasks
- [ ] Clears completion status and due date
- [ ] Opens edit page for the new todo

**Technical Tasks**:
- [ ] Add `TodoDuplicated` event
- [ ] Handle in BLoC (create copy with new ID)
- [ ] Add duplicate button to detail page
- [ ] Navigate to edit page after creation

**Files**:
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`
- `lib/presentation/pages/todo_detail_page.dart`

---

### #017: Archive vs Delete
**Priority**: P1 | **Size**: M

**User Story**: As a user, I want to archive completed todos instead of deleting them so I can review my history.

**Acceptance Criteria**:
- [ ] "Archive" action (swipe or menu)
- [ ] Archived todos hidden from main list
- [ ] "View Archive" in settings or menu
- [ ] Restore from archive
- [ ] Permanent delete from archive
- [ ] Auto-archive completed after X days (optional setting)

**Technical Tasks**:
- [ ] Add `isArchived` field to Todo entity
- [ ] Add `archivedAt` timestamp
- [ ] Database migration (schema v2)
- [ ] Filter archived from main queries
- [ ] Create ArchivePage
- [ ] Add archive/restore events to BLoC

**Schema Change**:
```sql
ALTER TABLE todos ADD COLUMN is_archived INTEGER DEFAULT 0;
ALTER TABLE todos ADD COLUMN archived_at INTEGER;
```

**Files**:
- `lib/domain/entities/todo.dart`
- `lib/data/datasources/local/database.dart` (migration)
- `lib/presentation/pages/archive_page.dart` (new)
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`

---

### #018: Quick actions menu
**Priority**: P2 | **Size**: S

**User Story**: As a user, I want to long-press a todo to see a context menu with quick actions.

**Acceptance Criteria**:
- [ ] Long-press shows popup menu
- [ ] Actions: Complete, Edit, Duplicate, Archive, Delete
- [ ] Haptic feedback on long-press
- [ ] Works alongside swipe gestures

**Technical Tasks**:
- [ ] Add `GestureDetector` with `onLongPress`
- [ ] Create `showMenu` with positioned popup
- [ ] Wire up actions to existing BLoC events

**Files**:
- `lib/presentation/pages/home_page.dart`

---

### #019: Todo templates
**Priority**: P2 | **Size**: M | **Depends on**: #012

**User Story**: As a user, I want to save a todo as a template so I can quickly create recurring task structures.

**Acceptance Criteria**:
- [ ] "Save as Template" in detail page
- [ ] Templates include title, description, priority, subtasks
- [ ] "Create from Template" option in add sheet
- [ ] Manage templates in settings

**Technical Tasks**:
- [ ] Create `TodoTemplate` entity
- [ ] Add templates table in database
- [ ] Create template management UI
- [ ] Integrate with add todo flow

**Files**:
- `lib/domain/entities/todo_template.dart` (new)
- `lib/data/datasources/local/database.dart`
- `lib/presentation/pages/templates_page.dart` (new)
- `lib/presentation/widgets/add_todo_sheet.dart`

---

## Key Technical Considerations

### Database Migrations
Phase 3 introduces schema changes:
1. New `subtasks` table (#012)
2. New columns on `todos`: `is_archived`, `archived_at` (#017)

Use Drift migrations:
```dart
@override
int get schemaVersion => 2;

@override
MigrationStrategy get migration => MigrationStrategy(
  onUpgrade: (migrator, from, to) async {
    if (from < 2) {
      await migrator.createTable(subtasks);
      await migrator.addColumn(todos, todos.isArchived);
      await migrator.addColumn(todos, todos.archivedAt);
    }
  },
);
```

### Natural Language Parser
Consider using a simple regex-based parser first. Libraries like `chrono` exist for JS but Dart alternatives are limited. Build a focused parser for the supported patterns.

### Keyboard Shortcuts
Use Flutter's `Shortcuts` widget with `LogicalKeySet`:
```dart
Shortcuts(
  shortcuts: {
    LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyN): AddTodoIntent(),
  },
  child: Actions(
    actions: {
      AddTodoIntent: CallbackAction<AddTodoIntent>(onInvoke: (_) => _showAddSheet()),
    },
    child: child,
  ),
)
```

---

## Verification

1. `fvm flutter analyze lib/` - No errors
2. Subtasks: Create todo with 3 subtasks, verify progress shows
3. Due time: Set "tomorrow 3pm", verify display and overdue logic
4. NLP: Type "meeting tomorrow 2pm !high", verify parsing
5. Shortcuts: Press Cmd+N, verify add sheet opens
6. Duplicate: Duplicate todo, verify copy created
7. Archive: Archive todo, verify hidden, restore works

---

## Files Summary

### New Files
| File | Purpose |
|------|---------|
| `lib/domain/entities/subtask.dart` | Subtask entity |
| `lib/data/models/subtask_model.dart` | Subtask data model |
| `lib/presentation/widgets/subtask_list.dart` | Subtask UI component |
| `lib/core/services/natural_language_parser.dart` | NLP parsing service |
| `lib/domain/value_objects/parsed_todo_input.dart` | Parsed input result |
| `lib/presentation/widgets/parsed_input_preview.dart` | NLP preview widget |
| `lib/presentation/widgets/keyboard_shortcuts.dart` | Shortcut handling |
| `lib/presentation/pages/archive_page.dart` | Archive view |
| `lib/domain/entities/todo_template.dart` | Template entity |
| `lib/presentation/pages/templates_page.dart` | Template management |

### Modified Files
| File | Changes |
|------|---------|
| `lib/domain/entities/todo.dart` | Add subtasks, isArchived, archivedAt |
| `lib/data/datasources/local/database.dart` | Add tables, migration |
| `lib/presentation/bloc/todo_state.dart` | Add selectedIndex for keyboard nav |
| `lib/presentation/bloc/todo_event.dart` | Add subtask, archive, duplicate events |
| `lib/presentation/bloc/todo_bloc.dart` | Handle new events |
| `lib/presentation/pages/home_page.dart` | Keyboard shortcuts, quick actions |
| `lib/presentation/pages/todo_detail_page.dart` | Subtasks section, archive button |
| `lib/presentation/widgets/add_todo_sheet.dart` | NLP input, time picker |
