# #008: Grouped list view (Pending vs Completed sections)

**Priority**: P1 | **Size**: M | **Depends on**: #006

## User Story
As a user, I want pending items separate from completed items to focus on what needs doing.

## Acceptance Criteria
- [ ] "Pending" section header with count
- [ ] "Completed" section header (collapsible)
- [ ] Items sorted within each section
- [ ] Smooth animation when item changes section

## Technical Tasks
- [ ] Create `SectionHeader` widget
- [ ] Add `isCompletedSectionCollapsed` to state
- [ ] Refactor HomePage to use grouped list
- [ ] Consider `CustomScrollView` with `SliverList`

## Files
- `lib/presentation/widgets/section_header.dart` (new)
- `lib/presentation/bloc/todo_state.dart`
- `lib/presentation/pages/home_page.dart`

## Notes
- Collapsed state should persist in local storage
- Animation should be subtle and not jarring
