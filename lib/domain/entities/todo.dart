import 'package:equatable/equatable.dart';

/// Pure domain entity representing a todo item.
class Todo extends Equatable {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final int priority;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime updatedAt;

  const Todo({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.priority = 1,
    required this.createdAt,
    this.dueDate,
    required this.updatedAt,
  });

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    int? priority,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? updatedAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        isCompleted,
        priority,
        createdAt,
        dueDate,
        updatedAt,
      ];
}
