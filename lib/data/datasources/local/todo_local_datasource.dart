import 'package:drift/drift.dart';

import '../../../domain/entities/todo.dart' as entity;
import 'database.dart';

class TodoLocalDatasource {
  final AppDatabase _database;

  TodoLocalDatasource(this._database);

  Stream<List<entity.Todo>> watchTodos() {
    return _database.watchAllTodos().map(
          (todos) => todos.map(_mapDriftToEntity).toList(),
        );
  }

  Future<List<entity.Todo>> getTodos() async {
    final todos = await _database.getAllTodos();
    return todos.map(_mapDriftToEntity).toList();
  }

  Future<entity.Todo?> getTodoById(String id) async {
    final todo = await _database.getTodoById(id);
    return todo != null ? _mapDriftToEntity(todo) : null;
  }

  Future<void> insertTodo(entity.Todo todo) async {
    await _database.insertTodo(_mapEntityToCompanion(todo));
  }

  Future<void> updateTodo(entity.Todo todo) async {
    await _database.updateTodo(todo.id, _mapEntityToCompanion(todo));
  }

  Future<void> deleteTodo(String id) async {
    await _database.deleteTodoById(id);
  }

  Future<void> toggleTodo(String id) async {
    await _database.toggleTodoCompletion(id);
  }

  entity.Todo _mapDriftToEntity(Todo driftTodo) {
    return entity.Todo(
      id: driftTodo.id,
      title: driftTodo.title,
      description: driftTodo.description,
      isCompleted: driftTodo.isCompleted,
      priority: driftTodo.priority,
      createdAt: driftTodo.createdAt,
      dueDate: driftTodo.dueDate,
      updatedAt: driftTodo.updatedAt,
    );
  }

  TodosCompanion _mapEntityToCompanion(entity.Todo todo) {
    return TodosCompanion(
      id: Value(todo.id),
      title: Value(todo.title),
      description: Value(todo.description),
      isCompleted: Value(todo.isCompleted),
      priority: Value(todo.priority),
      createdAt: Value(todo.createdAt),
      dueDate: Value(todo.dueDate),
      updatedAt: Value(todo.updatedAt),
    );
  }
}
