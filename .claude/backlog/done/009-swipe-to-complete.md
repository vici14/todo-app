# #009: Swipe-to-complete action

**Priority**: P1 | **Size**: S

## User Story
As a user, I want to swipe right to mark todos complete for quick interaction.

## Acceptance Criteria
- [ ] Swipe right: Toggle completion (green background + checkmark)
- [ ] Swipe left: Delete (existing red background)
- [ ] Works on both pending and completed todos

## Technical Tasks
- [ ] Update Dismissible in `_TodoListItem`
- [ ] Change direction to `horizontal`
- [ ] Add `confirmDismiss` callback
- [ ] Add `secondaryBackground` for complete action

## Files
- `lib/presentation/pages/home_page.dart`

## Notes
- Swipe right should toggle, not permanently complete
- Visual feedback should be clear (green = complete, red = delete)
