import 'package:equatable/equatable.dart';

import '../entities/todo.dart';

/// Filter criteria for todos.
enum TodoStatusFilter { all, pending, completed }

enum TodoPriorityFilter { all, high, medium, low }

enum TodoDueDateFilter { all, overdue, today, upcoming, noDueDate }

/// Value object representing active filter criteria.
class TodoFilter extends Equatable {
  final TodoStatusFilter status;
  final TodoPriorityFilter priority;
  final TodoDueDateFilter dueDate;

  const TodoFilter({
    this.status = TodoStatusFilter.all,
    this.priority = TodoPriorityFilter.all,
    this.dueDate = TodoDueDateFilter.all,
  });

  static const empty = TodoFilter();

  bool get hasActiveFilters =>
      status != TodoStatusFilter.all ||
      priority != TodoPriorityFilter.all ||
      dueDate != TodoDueDateFilter.all;

  /// Returns true if the todo matches all active filter criteria.
  bool matches(Todo todo) {
    if (!_matchesStatus(todo)) return false;
    if (!_matchesPriority(todo)) return false;
    if (!_matchesDueDate(todo)) return false;
    return true;
  }

  bool _matchesStatus(Todo todo) {
    switch (status) {
      case TodoStatusFilter.all:
        return true;
      case TodoStatusFilter.pending:
        return !todo.isCompleted;
      case TodoStatusFilter.completed:
        return todo.isCompleted;
    }
  }

  bool _matchesPriority(Todo todo) {
    switch (priority) {
      case TodoPriorityFilter.all:
        return true;
      case TodoPriorityFilter.high:
        return todo.priority == 3;
      case TodoPriorityFilter.medium:
        return todo.priority == 2;
      case TodoPriorityFilter.low:
        return todo.priority == 1;
    }
  }

  bool _matchesDueDate(Todo todo) {
    switch (dueDate) {
      case TodoDueDateFilter.all:
        return true;
      case TodoDueDateFilter.overdue:
        return todo.isOverdue;
      case TodoDueDateFilter.today:
        return todo.isDueToday;
      case TodoDueDateFilter.upcoming:
        return _isUpcoming(todo);
      case TodoDueDateFilter.noDueDate:
        return todo.dueDate == null;
    }
  }

  bool _isUpcoming(Todo todo) {
    if (todo.dueDate == null || todo.isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(
      todo.dueDate!.year,
      todo.dueDate!.month,
      todo.dueDate!.day,
    );
    final sevenDaysFromNow = today.add(const Duration(days: 7));
    return dueDay.isAfter(today) && !dueDay.isAfter(sevenDaysFromNow);
  }

  TodoFilter copyWith({
    TodoStatusFilter? status,
    TodoPriorityFilter? priority,
    TodoDueDateFilter? dueDate,
  }) {
    return TodoFilter(
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  List<Object?> get props => [status, priority, dueDate];
}
