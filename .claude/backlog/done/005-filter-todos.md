# #005: Filter todos by status, priority, due date

**Priority**: P0 | **Size**: M

## User Story
As a user, I want to filter my todos by completion status, priority, or due date to focus on specific tasks.

## Acceptance Criteria
- [ ] Filter icon opens bottom sheet
- [ ] Filter by: Pending/Completed, High/Medium/Low priority
- [ ] Filter by: Today, Overdue, Upcoming (7 days), No due date
- [ ] Active filter shown as chip, clearable
- [ ] Filters compose with search

## Technical Tasks
- [ ] Create `TodoFilter` value object in domain
- [ ] Add `activeFilter` to TodoState
- [ ] Add `TodoFilterChanged`/`TodoFilterCleared` events
- [ ] Create `FilterSheet` widget
- [ ] Update HomePage UI

## Files
- `lib/domain/value_objects/todo_filter.dart` (new)
- `lib/presentation/bloc/todo_state.dart`
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/widgets/filter_sheet.dart` (new)
- `lib/presentation/pages/home_page.dart`

## Notes
- Multiple filters can be active simultaneously
- Filter state should be preserved across navigation
