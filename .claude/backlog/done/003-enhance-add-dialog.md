# Ticket #3: Enhance add todo dialog

**Status**: Done
**Priority**: P1
**Complexity**: Small (S)

---

## User Story

As a user, I want to set priority and due date when creating a todo so that I can organize tasks from the start.

## Acceptance Criteria

- [x] Given I open add dialog, when I view the form, then I see priority selector (Low/Medium/High)
- [x] Given I open add dialog, when I view the form, then I see due date picker
- [x] Given I select priority High, when I save, then todo has priority=3
- [x] Given I pick a due date, when I save, then dueDate is persisted
- [x] Given I leave priority unset, when I save, then default priority (Low) is used
- [x] Given I leave due date unset, when I save, then dueDate is null

## Technical Tasks

1. **Presentation**: Enhance _showAddTodoDialog in HomePage
   - File: `lib/presentation/pages/home_page.dart`
   - Add: DropdownButton or SegmentedButton for priority
   - Add: TextButton that opens DatePicker

2. **UI/UX Option**: Extract to AddTodoBottomSheet
   - Better UX than cramped AlertDialog
   - File: `lib/presentation/widgets/add_todo_sheet.dart`

---

## Implementation Log

| Date | Action | By |
|------|--------|-----|
| 2026-02-17 | Created AddTodoSheet with priority selector and due date picker | Flutter Specialist |
| 2026-02-17 | Updated theme colors for priority selector | Flutter Specialist |

## Review Checklist

- [x] Priority selector works correctly
- [x] Date picker shows and selects dates
- [x] Default values applied when unset
- [x] Form layout is usable (not cramped)
- [x] Existing add flow still works
