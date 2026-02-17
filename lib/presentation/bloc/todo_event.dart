import 'package:equatable/equatable.dart';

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

  const TodoAdded({
    required this.title,
    this.description,
    this.priority = 1,
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, priority, dueDate];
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

  const TodoUpdated({
    required this.id,
    required this.title,
    this.description,
    this.priority = 1,
    this.dueDate,
  });

  @override
  List<Object?> get props => [id, title, description, priority, dueDate];
}

final class TodosUpdatedFromStream extends TodoEvent {
  const TodosUpdatedFromStream();
}
