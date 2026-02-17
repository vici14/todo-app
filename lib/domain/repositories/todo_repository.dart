import '../entities/todo.dart';

/// Abstract interface for todo data operations.
/// Implementations handle local storage and cloud sync.
abstract class TodoRepository {
  Future<List<Todo>> getTodos();

  Future<Todo?> getTodoById(String id);

  Future<void> addTodo(Todo todo);

  Future<void> updateTodo(Todo todo);

  Future<void> deleteTodo(String id);

  Future<void> toggleTodo(String id);

  Stream<List<Todo>> watchTodos();

  Future<void> syncWithCloud();
}
