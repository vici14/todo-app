# #018: Quick Actions Menu

**Priority**: P2 | **Size**: S

## User Story
As a user, I want to long-press a todo to see a context menu with quick actions.

## Acceptance Criteria
- [ ] Long-press shows popup menu
- [ ] Actions: Complete, Edit, Duplicate, Archive, Delete
- [ ] Haptic feedback on long-press
- [ ] Works alongside swipe gestures
- [ ] Menu positioned near press location

## Actions

| Action | Icon | Description |
|--------|------|-------------|
| Toggle Complete | ☑️/☐ | Mark complete/incomplete |
| Edit | ✏️ | Open edit page |
| Duplicate | 📋 | Create copy |
| Set Priority | 🔴🟡🟢 | Submenu for priority |
| Archive | 📦 | Move to archive |
| Delete | 🗑️ | Delete with undo |

## Technical Tasks
- [ ] Add `GestureDetector` with `onLongPressStart`
- [ ] Use `showMenu` with calculated position
- [ ] Add haptic feedback (`HapticFeedback.mediumImpact`)
- [ ] Wire up actions to existing BLoC events
- [ ] Prevent conflict with Dismissible swipe

## Files
- `lib/presentation/pages/home_page.dart`
- `lib/presentation/widgets/todo_context_menu.dart` (new)

## Implementation

```dart
void _showContextMenu(BuildContext context, Todo todo, Offset position) {
  HapticFeedback.mediumImpact();

  showMenu<String>(
    context: context,
    position: RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      position.dx + 1,
      position.dy + 1,
    ),
    items: [
      PopupMenuItem(
        value: 'toggle',
        child: ListTile(
          leading: Icon(todo.isCompleted ? Icons.undo : Icons.check),
          title: Text(todo.isCompleted ? 'Mark Incomplete' : 'Mark Complete'),
        ),
      ),
      PopupMenuItem(value: 'edit', child: ...),
      PopupMenuItem(value: 'duplicate', child: ...),
      const PopupMenuDivider(),
      PopupMenuItem(value: 'archive', child: ...),
      PopupMenuItem(value: 'delete', child: ...),
    ],
  ).then((value) => _handleMenuAction(context, todo, value));
}
```

## UI Mockup

```
          ┌─────────────────────┐
          │ ☑ Mark Complete     │
          │ ✏️ Edit             │
          │ 📋 Duplicate        │
          ├─────────────────────┤
          │ 🔴 High Priority    │
          │ 🟡 Medium Priority  │
          │ 🟢 Low Priority     │
          ├─────────────────────┤
          │ 📦 Archive          │
          │ 🗑️ Delete           │
          └─────────────────────┘
```

## Notes
- Menu should dismiss when tapping outside
- Consider adding to right-click on desktop
- Priority submenu may be too complex - consider removing
