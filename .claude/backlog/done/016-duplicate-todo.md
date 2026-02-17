# #016: Duplicate Todo

**Priority**: P1 | **Size**: S

## User Story
As a user, I want to duplicate an existing todo to quickly create similar tasks.

## Acceptance Criteria
- [ ] "Duplicate" button in detail page
- [ ] Copies: title, description, priority, subtasks
- [ ] Clears: completion status, due date
- [ ] New todo has fresh ID and timestamps
- [ ] Opens edit page for the new todo
- [ ] Works from keyboard shortcut (Cmd+D)

## Technical Tasks
- [ ] Add `TodoDuplicated` event with source todo ID
- [ ] Handle in BLoC: create copy with new ID, reset status
- [ ] If subtasks exist, duplicate them too
- [ ] Add duplicate icon button to detail page AppBar
- [ ] Navigate to edit page after creation
- [ ] Add to quick actions menu (#018)

## Files
- `lib/presentation/bloc/todo_event.dart`
- `lib/presentation/bloc/todo_bloc.dart`
- `lib/presentation/pages/todo_detail_page.dart`

## Implementation

```dart
// Event
final class TodoDuplicated extends TodoEvent {
  final String sourceId;
  const TodoDuplicated(this.sourceId);
}

// Handler
Future<void> _onTodoDuplicated(TodoDuplicated event, Emitter emit) async {
  final source = state.todos.firstWhere((t) => t.id == event.sourceId);

  final newTodo = await _addTodo(
    title: '${source.title} (copy)',
    description: source.description,
    priority: source.priority,
    dueDate: null, // Clear due date
  );

  // Duplicate subtasks if any
  for (final subtask in source.subtasks) {
    await _addSubtask(todoId: newTodo.id, title: subtask.title);
  }

  // Navigation handled in UI
}
```

## UI

Detail page AppBar:
```
[←] Todo Details                    [📋] [🗑️]
                                     ↑
                                  Duplicate
```

## Notes
- Title gets " (copy)" suffix to differentiate
- User can edit title in the edit page that opens
- Consider bulk duplicate in future (select multiple)
