import '../entities/todo.dart';

/// Fields by which todos can be sorted.
enum TodoSortField { createdAt, dueDate, priority }

/// Sort direction.
enum TodoSortOrder { ascending, descending }

/// Value object for sort configuration.
class TodoSort {
  final TodoSortField field;
  final TodoSortOrder order;

  const TodoSort({
    this.field = TodoSortField.createdAt,
    this.order = TodoSortOrder.descending,
  });

  static const defaultSort = TodoSort();

  /// Comparator for sorting todos.
  int compare(Todo a, Todo b) {
    final multiplier = order == TodoSortOrder.ascending ? 1 : -1;

    switch (field) {
      case TodoSortField.createdAt:
        return a.createdAt.compareTo(b.createdAt) * multiplier;

      case TodoSortField.dueDate:
        // Todos without due date go to end
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!) * multiplier;

      case TodoSortField.priority:
        return a.priority.compareTo(b.priority) * multiplier;
    }
  }

  TodoSort copyWith({
    TodoSortField? field,
    TodoSortOrder? order,
  }) {
    return TodoSort(
      field: field ?? this.field,
      order: order ?? this.order,
    );
  }

  /// Toggle sort order.
  TodoSort toggleOrder() {
    return copyWith(
      order: order == TodoSortOrder.ascending
          ? TodoSortOrder.descending
          : TodoSortOrder.ascending,
    );
  }
}
