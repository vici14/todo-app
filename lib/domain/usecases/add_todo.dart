import 'package:uuid/uuid.dart';

import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class AddTodo {
  final TodoRepository _repository;
  final Uuid _uuid;

  AddTodo(this._repository, this._uuid);

  Future<Todo> call({
    required String title,
    String? description,
    int priority = 1,
    DateTime? dueDate,
    int estimatedPomodoros = 0,
  }) async {
    final now = DateTime.now();
    final todo = Todo(
      id: _uuid.v4(),
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
      createdAt: now,
      updatedAt: now,
      estimatedPomodoros: estimatedPomodoros,
    );

    await _repository.addTodo(todo);
    return todo;
  }
}
