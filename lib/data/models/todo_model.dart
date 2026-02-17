import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/todo.dart';

part 'todo_model.freezed.dart';
part 'todo_model.g.dart';

@freezed
abstract class TodoModel with _$TodoModel {
  const factory TodoModel({
    required String id,
    required String title,
    String? description,
    @Default(false) bool isCompleted,
    @Default(1) int priority,
    required DateTime createdAt,
    DateTime? dueDate,
    required DateTime updatedAt,
  }) = _TodoModel;

  const TodoModel._();

  factory TodoModel.fromJson(Map<String, dynamic> json) =>
      _$TodoModelFromJson(json);

  factory TodoModel.fromEntity(Todo todo) => TodoModel(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        isCompleted: todo.isCompleted,
        priority: todo.priority,
        createdAt: todo.createdAt,
        dueDate: todo.dueDate,
        updatedAt: todo.updatedAt,
      );

  Todo toEntity() => Todo(
        id: id,
        title: title,
        description: description,
        isCompleted: isCompleted,
        priority: priority,
        createdAt: createdAt,
        dueDate: dueDate,
        updatedAt: updatedAt,
      );
}
