# #010: Undo delete with SnackBar

**Priority**: P1 | **Size**: M

## User Story
As a user, I want to undo accidental deletes to prevent losing important todos.

## Acceptance Criteria
- [ ] SnackBar appears after delete with "Undo" button
- [ ] Tap "Undo" restores the todo
- [ ] Auto-dismisses after 5 seconds (permanent delete)
- [ ] New delete dismisses previous SnackBar

## Technical Tasks
- [ ] Add `recentlyDeletedTodo` to TodoState
- [ ] Add `TodoDeleteUndone` event
- [ ] Store todo before delete in BLoC
- [ ] Show SnackBar via BlocListener

## Files
- `lib/presentation/bloc/todo_state.dart`
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`
- `lib/presentation/pages/home_page.dart`

## Notes
- Only one "recently deleted" todo at a time
- Undo should re-add with same ID and timestamps
