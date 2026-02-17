# #004: Search todos by title and description

**Priority**: P0 | **Size**: M

## User Story
As a user, I want to search my todos by typing keywords so I can quickly find specific items.

## Acceptance Criteria
- [ ] Search icon in AppBar expands to search field
- [ ] Filters list as user types (case-insensitive)
- [ ] Matches title and description
- [ ] "No matching todos" message when empty

## Technical Tasks
- [ ] Add `searchQuery` to TodoState
- [ ] Add `TodoSearchChanged(String query)` event
- [ ] Handle in TodoBloc (in-memory filter)
- [ ] Add search UI to HomePage AppBar

## Files
- `lib/presentation/bloc/todo_state.dart`
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`
- `lib/presentation/pages/home_page.dart`

## Notes
- Search should be debounced to avoid excessive filtering
- Clear button should appear when search has text
