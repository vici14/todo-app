import 'dart:async';
import 'dart:developer' as developer;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/local/shared_storage.dart';
import '../datasources/local/todo_local_datasource.dart';
import '../datasources/remote/todo_remote_datasource.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDatasource _localDatasource;
  final SharedWidgetStorage _widgetStorage;
  final TodoRemoteDatasource? _remoteDatasource;
  final Connectivity _connectivity;

  RealtimeChannel? _realtimeChannel;
  StreamSubscription? _connectivitySubscription;

  TodoRepositoryImpl(
    this._localDatasource,
    this._widgetStorage, {
    TodoRemoteDatasource? remoteDatasource,
    Connectivity? connectivity,
  })  : _remoteDatasource = remoteDatasource,
        _connectivity = connectivity ?? Connectivity();

  void initialize() {
    _setupRealtimeSubscription();
    _setupConnectivityListener();
  }

  void _setupRealtimeSubscription() {
    final remote = _remoteDatasource;
    if (remote == null) return;

    _realtimeChannel = remote.subscribeToChanges(
      onInsert: (model) async {
        final existing = await _localDatasource.getTodoById(model.id);
        if (existing == null) {
          await _localDatasource.insertTodo(model.toEntity());
          await _syncWidgetData();
        }
      },
      onUpdate: (model) async {
        final existing = await _localDatasource.getTodoById(model.id);
        if (existing != null &&
            model.updatedAt.isAfter(existing.updatedAt)) {
          await _localDatasource.updateTodo(model.toEntity());
          await _syncWidgetData();
        }
      },
      onDelete: (id) async {
        await _localDatasource.deleteTodo(id);
        await _syncWidgetData();
      },
    );
  }

  void _setupConnectivityListener() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        final hasConnection = results.any((r) => r != ConnectivityResult.none);
        if (hasConnection) {
          syncWithCloud();
        }
      },
    );
  }

  @override
  Future<List<Todo>> getTodos() async {
    return _localDatasource.getTodos();
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    return _localDatasource.getTodoById(id);
  }

  @override
  Future<void> addTodo(Todo todo) async {
    await _localDatasource.insertTodo(todo);
    await _syncWidgetData();
    _syncToCloudInBackground(todo);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    await _localDatasource.updateTodo(todo);
    await _syncWidgetData();
    _syncToCloudInBackground(todo);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _localDatasource.deleteTodo(id);
    await _syncWidgetData();
    _deleteFromCloudInBackground(id);
  }

  @override
  Future<void> toggleTodo(String id) async {
    await _localDatasource.toggleTodo(id);
    await _syncWidgetData();

    final todo = await _localDatasource.getTodoById(id);
    if (todo != null) {
      _syncToCloudInBackground(todo);
    }
  }

  @override
  Stream<List<Todo>> watchTodos() {
    return _localDatasource.watchTodos();
  }

  // Archive operations
  @override
  Stream<List<Todo>> watchArchivedTodos() {
    return _localDatasource.watchArchivedTodos();
  }

  @override
  Future<List<Todo>> getArchivedTodos() {
    return _localDatasource.getArchivedTodos();
  }

  @override
  Future<int> getArchivedCount() {
    return _localDatasource.getArchivedCount();
  }

  @override
  Future<void> archiveTodo(String id) async {
    await _localDatasource.archiveTodo(id);
    await _syncWidgetData();
  }

  @override
  Future<void> restoreTodo(String id) async {
    await _localDatasource.restoreTodo(id);
    await _syncWidgetData();
  }

  @override
  Future<void> syncWithCloud() async {
    final remote = _remoteDatasource;
    if (remote == null) return;

    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      final hasConnection =
          connectivityResults.any((r) => r != ConnectivityResult.none);
      if (!hasConnection) return;

      final localTodos = await _localDatasource.getTodos();
      final remoteTodos = await remote.getTodos();

      final mergedTodos = _mergeTodos(localTodos, remoteTodos);

      for (final todo in mergedTodos) {
        await _localDatasource.insertTodo(todo);
      }

      final modelsToSync =
          mergedTodos.map((t) => TodoModel.fromEntity(t)).toList();
      await remote.upsertTodos(modelsToSync);

      await _syncWidgetData();
    } catch (e) {
      developer.log('Sync failed: $e');
    }
  }

  List<Todo> _mergeTodos(List<Todo> local, List<TodoModel> remote) {
    final merged = <String, Todo>{};

    for (final todo in local) {
      merged[todo.id] = todo;
    }

    for (final model in remote) {
      final entity = model.toEntity();
      final existing = merged[entity.id];

      if (existing == null ||
          entity.updatedAt.isAfter(existing.updatedAt)) {
        merged[entity.id] = entity;
      }
    }

    return merged.values.toList();
  }

  void _syncToCloudInBackground(Todo todo) {
    final remote = _remoteDatasource;
    if (remote == null) return;

    Future(() async {
      try {
        final connectivityResults = await _connectivity.checkConnectivity();
        final hasConnection =
            connectivityResults.any((r) => r != ConnectivityResult.none);
        if (!hasConnection) return;

        await remote.upsertTodo(TodoModel.fromEntity(todo));
      } catch (e) {
        developer.log('Background sync failed: $e');
      }
    });
  }

  void _deleteFromCloudInBackground(String id) {
    final remote = _remoteDatasource;
    if (remote == null) return;

    Future(() async {
      try {
        final connectivityResults = await _connectivity.checkConnectivity();
        final hasConnection =
            connectivityResults.any((r) => r != ConnectivityResult.none);
        if (!hasConnection) return;

        await remote.deleteTodo(id);
      } catch (e) {
        developer.log('Background delete failed: $e');
      }
    });
  }

  Future<void> _syncWidgetData() async {
    final todos = await _localDatasource.getTodos();
    await _widgetStorage.updateWidgetData(todos);
  }

  void dispose() {
    _realtimeChannel?.unsubscribe();
    _connectivitySubscription?.cancel();
  }
}
