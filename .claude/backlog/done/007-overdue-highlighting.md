# #007: Visual overdue highlighting

**Priority**: P0 | **Size**: S

## User Story
As a user, I want to see which todos are overdue or due soon at a glance.

## Acceptance Criteria
- [ ] Overdue (past due, not completed): Red text/indicator
- [ ] Due today: Orange/warning indicator
- [ ] Due within 3 days: Subtle warning
- [ ] Completed todos never show as overdue

## Technical Tasks
- [ ] Add `isOverdue`, `isDueToday`, `isDueSoon` getters to Todo entity
- [ ] Update `_TodoListItem` with due date subtitle + color
- [ ] Update `TodoDetailPage` due date row styling

## Files
- `lib/domain/entities/todo.dart`
- `lib/presentation/pages/home_page.dart`
- `lib/presentation/pages/todo_detail_page.dart`

## Notes
- Colors should respect theme (light/dark mode)
- Use AppThemeExtension for consistent colors
