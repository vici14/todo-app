import 'package:equatable/equatable.dart';

/// A subtask within a todo item.
class Subtask extends Equatable {
  final String id;
  final String todoId;
  final String title;
  final bool isCompleted;
  final int sortOrder;
  final DateTime createdAt;

  const Subtask({
    required this.id,
    required this.todoId,
    required this.title,
    this.isCompleted = false,
    this.sortOrder = 0,
    required this.createdAt,
  });

  Subtask copyWith({
    String? id,
    String? todoId,
    String? title,
    bool? isCompleted,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return Subtask(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, todoId, title, isCompleted, sortOrder, createdAt];
}
