import '../repositories/todo_repository.dart';

class UpdateTodo {
  final TodoRepository _repository;

  UpdateTodo(this._repository);

  Future<void> call({
    required String id,
    required String title,
    String? description,
    int priority = 1,
    DateTime? dueDate,
    int estimatedPomodoros = 0,
  }) async {
    final existing = await _repository.getTodoById(id);
    if (existing == null) return;

    final updated = existing.copyWith(
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
      estimatedPomodoros: estimatedPomodoros,
      updatedAt: DateTime.now(),
    );

    await _repository.updateTodo(updated);
  }
}
