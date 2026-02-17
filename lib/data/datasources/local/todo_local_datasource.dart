import 'package:drift/drift.dart';

import '../../../domain/entities/subtask.dart' as subtask_entity;
import '../../../domain/entities/todo.dart' as todo_entity;
import 'database.dart';

class TodoLocalDatasource {
  final AppDatabase _database;

  TodoLocalDatasource(this._database);

  // Todo operations (excludes archived by default)
  Stream<List<todo_entity.Todo>> watchTodos() {
    return _database.watchAllTodos().map(
          (todos) => todos.map(_mapDriftTodoToEntity).toList(),
        );
  }

  Future<List<todo_entity.Todo>> getTodos() async {
    final todos = await _database.getAllTodos();
    return todos.map(_mapDriftTodoToEntity).toList();
  }

  Future<todo_entity.Todo?> getTodoById(String id) async {
    final todo = await _database.getTodoById(id);
    return todo != null ? _mapDriftTodoToEntity(todo) : null;
  }

  Future<void> insertTodo(todo_entity.Todo todo) async {
    await _database.insertTodo(_mapTodoEntityToCompanion(todo));
  }

  Future<void> updateTodo(todo_entity.Todo todo) async {
    await _database.updateTodo(todo.id, _mapTodoEntityToCompanion(todo));
  }

  Future<void> deleteTodo(String id) async {
    await _database.deleteTodoById(id);
  }

  Future<void> toggleTodo(String id) async {
    await _database.toggleTodoCompletion(id);
  }

  // Archive operations
  Stream<List<todo_entity.Todo>> watchArchivedTodos() {
    return _database.watchArchivedTodos().map(
          (todos) => todos.map(_mapDriftTodoToEntity).toList(),
        );
  }

  Future<List<todo_entity.Todo>> getArchivedTodos() async {
    final todos = await _database.getArchivedTodos();
    return todos.map(_mapDriftTodoToEntity).toList();
  }

  Future<int> getArchivedCount() async {
    return _database.getArchivedCount();
  }

  Future<void> archiveTodo(String id) async {
    await _database.archiveTodo(id);
  }

  Future<void> restoreTodo(String id) async {
    await _database.restoreTodo(id);
  }

  // Subtask operations
  Future<List<subtask_entity.Subtask>> getSubtasksForTodo(String todoId) async {
    final subtasks = await _database.getSubtasksForTodo(todoId);
    return subtasks.map(_mapDriftSubtaskToEntity).toList();
  }

  Stream<List<subtask_entity.Subtask>> watchSubtasksForTodo(String todoId) {
    return _database.watchSubtasksForTodo(todoId).map(
          (subtasks) => subtasks.map(_mapDriftSubtaskToEntity).toList(),
        );
  }

  Future<void> insertSubtask(subtask_entity.Subtask subtask) async {
    await _database.insertSubtask(_mapSubtaskEntityToCompanion(subtask));
  }

  Future<void> updateSubtask(subtask_entity.Subtask subtask) async {
    await _database.updateSubtask(
      subtask.id,
      _mapSubtaskEntityToCompanion(subtask),
    );
  }

  Future<void> deleteSubtask(String id) async {
    await _database.deleteSubtask(id);
  }

  Future<void> toggleSubtask(String id) async {
    await _database.toggleSubtaskCompletion(id);
  }

  Future<void> reorderSubtasks(String todoId, List<String> orderedIds) async {
    await _database.reorderSubtasks(todoId, orderedIds);
  }

  // Mappers
  todo_entity.Todo _mapDriftTodoToEntity(Todo driftTodo) {
    return todo_entity.Todo(
      id: driftTodo.id,
      title: driftTodo.title,
      description: driftTodo.description,
      isCompleted: driftTodo.isCompleted,
      priority: driftTodo.priority,
      createdAt: driftTodo.createdAt,
      dueDate: driftTodo.dueDate,
      updatedAt: driftTodo.updatedAt,
      isArchived: driftTodo.isArchived,
      archivedAt: driftTodo.archivedAt,
      estimatedPomodoros: driftTodo.estimatedPomodoros,
    );
  }

  TodosCompanion _mapTodoEntityToCompanion(todo_entity.Todo todo) {
    return TodosCompanion(
      id: Value(todo.id),
      title: Value(todo.title),
      description: Value(todo.description),
      isCompleted: Value(todo.isCompleted),
      priority: Value(todo.priority),
      createdAt: Value(todo.createdAt),
      dueDate: Value(todo.dueDate),
      updatedAt: Value(todo.updatedAt),
      isArchived: Value(todo.isArchived),
      archivedAt: Value(todo.archivedAt),
      estimatedPomodoros: Value(todo.estimatedPomodoros),
    );
  }

  subtask_entity.Subtask _mapDriftSubtaskToEntity(Subtask driftSubtask) {
    return subtask_entity.Subtask(
      id: driftSubtask.id,
      todoId: driftSubtask.todoId,
      title: driftSubtask.title,
      isCompleted: driftSubtask.isCompleted,
      sortOrder: driftSubtask.sortOrder,
      createdAt: driftSubtask.createdAt,
    );
  }

  SubtasksCompanion _mapSubtaskEntityToCompanion(subtask_entity.Subtask subtask) {
    return SubtasksCompanion(
      id: Value(subtask.id),
      todoId: Value(subtask.todoId),
      title: Value(subtask.title),
      isCompleted: Value(subtask.isCompleted),
      sortOrder: Value(subtask.sortOrder),
      createdAt: Value(subtask.createdAt),
    );
  }
}
