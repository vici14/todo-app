# #006: Sort todos by different criteria

**Priority**: P0 | **Size**: S | **Depends on**: #005

## User Story
As a user, I want to sort my todos by due date, priority, or creation date to prioritize work.

## Acceptance Criteria
- [ ] Sort options in filter sheet
- [ ] Sort by: Due Date, Priority, Created Date
- [ ] Ascending/descending toggle
- [ ] Current sort shown in UI

## Technical Tasks
- [ ] Create `TodoSortField`/`TodoSortOrder` enums
- [ ] Add `sortField`, `sortOrder` to TodoState
- [ ] Add `TodoSortChanged` event
- [ ] Add sort section to FilterSheet

## Files
- `lib/domain/value_objects/todo_sort.dart` (new)
- `lib/presentation/bloc/todo_state.dart`
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/widgets/filter_sheet.dart`

## Notes
- Default sort: Created date descending (newest first)
- Todos without due dates should sort to end when sorting by due date
