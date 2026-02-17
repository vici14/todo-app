# #011: Empty state illustration

**Priority**: P2 | **Size**: S

## User Story
As a user, I want to see a friendly illustration when I have no todos.

## Acceptance Criteria
- [ ] No todos: Icon + "All done! Add a task to get started."
- [ ] No search results: "No matching todos"
- [ ] No filter results: "No todos match your filters"

## Technical Tasks
- [ ] Create `EmptyState` widget with icon, title, subtitle
- [ ] Replace simple text in HomePage
- [ ] Handle different empty state contexts

## Files
- `lib/presentation/widgets/empty_state.dart` (new)
- `lib/presentation/pages/home_page.dart`

## Notes
- Use Flutter's built-in icons (no external assets needed)
- Keep it simple and friendly
