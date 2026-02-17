# Ticket #1: Add UpdateTodo use case

**Status**: Done
**Priority**: P0
**Complexity**: Small (S)
**Blocks**: #2

---

## User Story

As a user, I want to edit my existing todos so that I can update the title, description, priority, or due date when requirements change.

## Acceptance Criteria

- [x] Given a todo exists, when I update its title, then the new title is persisted locally
- [x] Given a todo exists, when I update any field, then updatedAt is set to current time
- [x] Given I'm online, when I update a todo, then changes sync to Supabase in background
- [x] Given I update a todo, when widgets refresh, then they show updated data

## Technical Tasks

1. **Domain**: Create UpdateTodo use case
   - File: `lib/domain/usecases/update_todo.dart`
   - Pattern: Follow existing use case structure (AddTodo, DeleteTodo)

2. **Repository**: Add update method to TodoRepository
   - File: `lib/domain/repositories/todo_repository.dart`
   - Implementation: `lib/data/repositories/todo_repository_impl.dart`

3. **Presentation/BLoC**: Add TodoUpdated event
   - Files: `lib/presentation/bloc/todo_event.dart`, `lib/presentation/bloc/todo_bloc.dart`
   - Add handler similar to TodoAdded

4. **DI**: Register UpdateTodo use case
   - File: `lib/core/di/injection.dart`

---

## Implementation Log

| Date | Action | By |
|------|--------|-----|
| 2026-02-17 | Created UpdateTodo use case at `lib/domain/usecases/update_todo.dart` | Flutter Specialist |
| 2026-02-17 | Added TodoUpdated event to `todo_event.dart` | Flutter Specialist |
| 2026-02-17 | Added handler in `todo_bloc.dart` | Flutter Specialist |
| 2026-02-17 | Registered UpdateTodo in `injection.dart` | Flutter Specialist |
| 2026-02-17 | Repository already had updateTodo method - no changes needed | Flutter Specialist |

## Review Checklist

- [x] Code follows Clean Architecture
- [x] Use case is properly injected
- [x] BLoC event/state handled correctly
- [x] Local storage updated (via existing repo impl)
- [x] Widget bridge notified (via existing repo impl)
- [ ] Tests added (if applicable)
