# #013: Due date with time

**Priority**: P0 | **Size**: M

## User Story
As a user, I want to set a specific time for my due date so I can schedule tasks precisely.

## Acceptance Criteria
- [ ] Time picker appears after date selection
- [ ] Display time in list and detail views
- [ ] "Due at 3:00 PM" format
- [ ] Time is optional (date-only still works)
- [ ] Overdue calculation includes time
- [ ] Quick time buttons: Morning (9am), Noon, Afternoon (3pm), Evening (6pm)

## Technical Tasks
- [ ] Chain time picker after date picker in add/edit sheets
- [ ] Add quick time selection chips
- [ ] Update date formatting helpers to include time
- [ ] Adjust `isOverdue` getter to consider time component
- [ ] Update native widget JSON to include time
- [ ] Format: "Today at 3:00 PM", "Tomorrow at 9:00 AM"

## Files
- `lib/presentation/widgets/add_todo_sheet.dart`
- `lib/presentation/pages/todo_edit_page.dart`
- `lib/presentation/pages/home_page.dart`
- `lib/presentation/pages/todo_detail_page.dart`
- `lib/domain/entities/todo.dart` (update isOverdue logic)
- `lib/data/datasources/local/shared_storage.dart` (widget JSON)

## UI Flow

```
1. User taps "Select due date"
2. Date picker appears
3. User selects date → Time picker appears (or skip)
4. Quick buttons: [Morning] [Noon] [Afternoon] [Evening] [Custom] [Skip]
5. Result: "Tomorrow at 3:00 PM"
```

## Date/Time Formatting

| Scenario | Display |
|----------|---------|
| Today + time | "Today at 3:00 PM" |
| Tomorrow + time | "Tomorrow at 9:00 AM" |
| This week + time | "Wednesday at 2:30 PM" |
| Date only | "Dec 25, 2024" |
| Date + time | "Dec 25, 2024 at 10:00 AM" |

## Notes
- Time is stored in the existing `dueDate` DateTime field
- For "date only", time component is midnight (00:00)
- Consider timezone handling for future sync features
- Existing todos with date-only should continue to work
