import 'package:equatable/equatable.dart';

import '../../domain/value_objects/todo_filter.dart';
import '../../domain/value_objects/todo_sort.dart';

sealed class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

final class TodosLoaded extends TodoEvent {
  const TodosLoaded();
}

final class TodoAdded extends TodoEvent {
  final String title;
  final String? description;
  final int priority;
  final DateTime? dueDate;
  final int estimatedPomodoros;

  const TodoAdded({
    required this.title,
    this.description,
    this.priority = 1,
    this.dueDate,
    this.estimatedPomodoros = 0,
  });

  @override
  List<Object?> get props => [title, description, priority, dueDate, estimatedPomodoros];
}

final class TodoToggled extends TodoEvent {
  final String id;

  const TodoToggled(this.id);

  @override
  List<Object?> get props => [id];
}

final class TodoDeleted extends TodoEvent {
  final String id;

  const TodoDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

final class TodoUpdated extends TodoEvent {
  final String id;
  final String title;
  final String? description;
  final int priority;
  final DateTime? dueDate;
  final int estimatedPomodoros;

  const TodoUpdated({
    required this.id,
    required this.title,
    this.description,
    this.priority = 1,
    this.dueDate,
    this.estimatedPomodoros = 0,
  });

  @override
  List<Object?> get props => [id, title, description, priority, dueDate, estimatedPomodoros];
}

final class TodosUpdatedFromStream extends TodoEvent {
  const TodosUpdatedFromStream();
}

// Search
final class TodoSearchChanged extends TodoEvent {
  final String query;

  const TodoSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

// Filter
final class TodoFilterChanged extends TodoEvent {
  final TodoFilter filter;

  const TodoFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

final class TodoFilterCleared extends TodoEvent {
  const TodoFilterCleared();
}

// Sort
final class TodoSortChanged extends TodoEvent {
  final TodoSort sort;

  const TodoSortChanged(this.sort);

  @override
  List<Object?> get props => [sort];
}

// Undo
final class TodoDeleteUndone extends TodoEvent {
  const TodoDeleteUndone();
}

// Grouped list
final class TodoCompletedSectionToggled extends TodoEvent {
  const TodoCompletedSectionToggled();
}

// Subtasks
final class SubtaskAdded extends TodoEvent {
  final String todoId;
  final String title;

  const SubtaskAdded({required this.todoId, required this.title});

  @override
  List<Object?> get props => [todoId, title];
}

final class SubtaskToggled extends TodoEvent {
  final String subtaskId;

  const SubtaskToggled(this.subtaskId);

  @override
  List<Object?> get props => [subtaskId];
}

final class SubtaskDeleted extends TodoEvent {
  final String subtaskId;

  const SubtaskDeleted(this.subtaskId);

  @override
  List<Object?> get props => [subtaskId];
}

final class SubtasksReordered extends TodoEvent {
  final String todoId;
  final List<String> orderedIds;

  const SubtasksReordered({required this.todoId, required this.orderedIds});

  @override
  List<Object?> get props => [todoId, orderedIds];
}

final class SubtasksLoaded extends TodoEvent {
  final String todoId;

  const SubtasksLoaded(this.todoId);

  @override
  List<Object?> get props => [todoId];
}

// Duplicate
final class TodoDuplicated extends TodoEvent {
  final String sourceId;

  const TodoDuplicated(this.sourceId);

  @override
  List<Object?> get props => [sourceId];
}

// Archive
final class TodoArchived extends TodoEvent {
  final String id;

  const TodoArchived(this.id);

  @override
  List<Object?> get props => [id];
}

final class TodoRestored extends TodoEvent {
  final String id;

  const TodoRestored(this.id);

  @override
  List<Object?> get props => [id];
}

final class TodoPermanentlyDeleted extends TodoEvent {
  final String id;

  const TodoPermanentlyDeleted(this.id);

  @override
  List<Object?> get props => [id];
}
