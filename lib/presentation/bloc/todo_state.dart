import 'package:equatable/equatable.dart';

import '../../domain/entities/todo.dart';

enum TodoStatus { initial, loading, success, failure }

final class TodoState extends Equatable {
  final TodoStatus status;
  final List<Todo> todos;
  final String? errorMessage;

  const TodoState({
    this.status = TodoStatus.initial,
    this.todos = const [],
    this.errorMessage,
  });

  TodoState copyWith({
    TodoStatus? status,
    List<Todo>? todos,
    String? errorMessage,
  }) {
    return TodoState(
      status: status ?? this.status,
      todos: todos ?? this.todos,
      errorMessage: errorMessage,
    );
  }

  List<Todo> get pendingTodos =>
      todos.where((t) => !t.isCompleted).toList();

  List<Todo> get completedTodos =>
      todos.where((t) => t.isCompleted).toList();

  int get totalCount => todos.length;
  int get completedCount => completedTodos.length;
  int get pendingCount => pendingTodos.length;

  @override
  List<Object?> get props => [status, todos, errorMessage];
}
