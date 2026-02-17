# Ticket #2: Add edit todo screen

**Status**: Done
**Priority**: P0
**Complexity**: Medium (M)
**Blocked by**: #1 (completed)

---

## User Story

As a user, I want to tap on a todo and edit all its fields so that I can make changes without deleting and recreating.

## Acceptance Criteria

- [x] Given I'm on todo detail page, when I tap edit, then I see an edit form
- [x] Given I'm editing, when I change title and save, then the todo is updated
- [x] Given I'm editing, when I select a new priority, then it's saved correctly
- [x] Given I'm editing, when I pick a due date, then it's persisted
- [x] Given I'm editing, when I tap cancel, then no changes are saved
- [x] Given I save changes, when I return to list, then updated todo appears

## Technical Tasks

1. **Presentation**: Create TodoEditPage
   - File: `lib/presentation/pages/todo_edit_page.dart`
   - Include: Title TextField, Description TextField, Priority SegmentedButton, DatePicker

2. **Routing**: Add edit route
   - File: `lib/app.dart`
   - Route: `/todo/:id/edit`

3. **Integration**: Connect to BLoC
   - Dispatch TodoUpdated event on save

---

## Implementation Log

| Date | Action | By |
|------|--------|-----|
| 2026-02-17 | Created `TodoEditPage` with full form fields | Flutter Specialist |
| 2026-02-17 | Added route `/todo/:id/edit` in `app.dart` | Flutter Specialist |
| 2026-02-17 | Added FAB edit button to `TodoDetailPage` | Flutter Specialist |
| 2026-02-17 | Connected save to BLoC `TodoUpdated` event | Flutter Specialist |

## Review Checklist

- [x] Edit page matches app design
- [x] Form validation works
- [x] Save triggers BLoC update
- [x] Cancel returns without changes
- [x] Route navigation works correctly
- [x] Back button behavior correct
