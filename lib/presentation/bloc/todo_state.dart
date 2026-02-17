import 'package:equatable/equatable.dart';

import '../../domain/entities/todo.dart';
import '../../domain/value_objects/todo_filter.dart';
import '../../domain/value_objects/todo_sort.dart';

enum TodoStatus { initial, loading, success, failure }

final class TodoState extends Equatable {
  final TodoStatus status;
  final List<Todo> todos;
  final String? errorMessage;
  final String searchQuery;
  final TodoFilter filter;
  final TodoSort sort;
  final Todo? recentlyDeletedTodo;
  final bool isCompletedSectionCollapsed;
  final String? duplicatedTodoId;

  const TodoState({
    this.status = TodoStatus.initial,
    this.todos = const [],
    this.errorMessage,
    this.searchQuery = '',
    this.filter = const TodoFilter(),
    this.sort = const TodoSort(),
    this.recentlyDeletedTodo,
    this.isCompletedSectionCollapsed = false,
    this.duplicatedTodoId,
  });

  TodoState copyWith({
    TodoStatus? status,
    List<Todo>? todos,
    String? errorMessage,
    String? searchQuery,
    TodoFilter? filter,
    TodoSort? sort,
    Todo? recentlyDeletedTodo,
    bool clearRecentlyDeleted = false,
    bool? isCompletedSectionCollapsed,
    String? duplicatedTodoId,
    bool clearDuplicatedId = false,
  }) {
    return TodoState(
      status: status ?? this.status,
      todos: todos ?? this.todos,
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      recentlyDeletedTodo:
          clearRecentlyDeleted ? null : (recentlyDeletedTodo ?? this.recentlyDeletedTodo),
      isCompletedSectionCollapsed:
          isCompletedSectionCollapsed ?? this.isCompletedSectionCollapsed,
      duplicatedTodoId:
          clearDuplicatedId ? null : (duplicatedTodoId ?? this.duplicatedTodoId),
    );
  }

  /// Returns todos filtered by search query and active filters, then sorted.
  List<Todo> get filteredTodos {
    var result = todos.where((todo) {
      // Search filter
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final titleMatch = todo.title.toLowerCase().contains(query);
        final descMatch =
            todo.description?.toLowerCase().contains(query) ?? false;
        if (!titleMatch && !descMatch) return false;
      }
      // Active filter
      return filter.matches(todo);
    }).toList();

    // Sort
    result.sort(sort.compare);
    return result;
  }

  List<Todo> get pendingTodos =>
      filteredTodos.where((t) => !t.isCompleted).toList();

  List<Todo> get completedTodos =>
      filteredTodos.where((t) => t.isCompleted).toList();

  int get totalCount => todos.length;
  int get completedCount => todos.where((t) => t.isCompleted).length;
  int get pendingCount => todos.where((t) => !t.isCompleted).length;
  int get filteredCount => filteredTodos.length;

  bool get hasActiveSearch => searchQuery.isNotEmpty;
  bool get hasActiveFilters => filter.hasActiveFilters;
  bool get hasSearchOrFilter => hasActiveSearch || hasActiveFilters;

  /// Returns the appropriate empty state type.
  EmptyStateType get emptyStateType {
    if (todos.isEmpty) return EmptyStateType.noTodos;
    if (filteredTodos.isEmpty && hasActiveSearch) {
      return EmptyStateType.noSearchResults;
    }
    if (filteredTodos.isEmpty && hasActiveFilters) {
      return EmptyStateType.noFilterResults;
    }
    return EmptyStateType.none;
  }

  @override
  List<Object?> get props => [
        status,
        todos,
        errorMessage,
        searchQuery,
        filter,
        sort,
        recentlyDeletedTodo,
        isCompletedSectionCollapsed,
        duplicatedTodoId,
      ];
}

enum EmptyStateType { none, noTodos, noSearchResults, noFilterResults }
