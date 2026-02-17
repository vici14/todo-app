import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/todo_model.dart';

class TodoRemoteDatasource {
  final SupabaseClient _client;
  static const String _tableName = 'todos';

  TodoRemoteDatasource(this._client);

  Future<List<TodoModel>> getTodos() async {
    final response = await _client
        .from(_tableName)
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => TodoModel.fromJson(_mapFromSupabase(json)))
        .toList();
  }

  Future<TodoModel?> getTodoById(String id) async {
    final response =
        await _client.from(_tableName).select().eq('id', id).maybeSingle();

    if (response == null) return null;
    return TodoModel.fromJson(_mapFromSupabase(response));
  }

  Future<void> upsertTodo(TodoModel todo) async {
    await _client.from(_tableName).upsert(_mapToSupabase(todo.toJson()));
  }

  Future<void> deleteTodo(String id) async {
    await _client.from(_tableName).delete().eq('id', id);
  }

  Future<void> upsertTodos(List<TodoModel> todos) async {
    if (todos.isEmpty) return;

    final data = todos.map((t) => _mapToSupabase(t.toJson())).toList();
    await _client.from(_tableName).upsert(data);
  }

  Stream<List<TodoModel>> watchTodos() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data
            .map((json) => TodoModel.fromJson(_mapFromSupabase(json)))
            .toList());
  }

  RealtimeChannel subscribeToChanges({
    required void Function(TodoModel) onInsert,
    required void Function(TodoModel) onUpdate,
    required void Function(String) onDelete,
  }) {
    return _client
        .channel('todos_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: _tableName,
          callback: (payload) {
            final todo = TodoModel.fromJson(_mapFromSupabase(payload.newRecord));
            onInsert(todo);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: _tableName,
          callback: (payload) {
            final todo = TodoModel.fromJson(_mapFromSupabase(payload.newRecord));
            onUpdate(todo);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: _tableName,
          callback: (payload) {
            final id = payload.oldRecord['id'] as String;
            onDelete(id);
          },
        )
        .subscribe();
  }

  Map<String, dynamic> _mapToSupabase(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'title': json['title'],
      'description': json['description'],
      'is_completed': json['isCompleted'],
      'priority': json['priority'],
      'created_at': json['createdAt'],
      'due_date': json['dueDate'],
      'updated_at': json['updatedAt'],
    };
  }

  Map<String, dynamic> _mapFromSupabase(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'title': json['title'],
      'description': json['description'],
      'isCompleted': json['is_completed'],
      'priority': json['priority'],
      'createdAt': json['created_at'],
      'dueDate': json['due_date'],
      'updatedAt': json['updated_at'],
    };
  }
}
