import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/local/todo_local_datasource.dart';
import '../../domain/entities/subtask.dart';

class SubtaskState {
  final List<Subtask> subtasks;
  final bool isLoading;

  const SubtaskState({
    this.subtasks = const [],
    this.isLoading = false,
  });

  SubtaskState copyWith({
    List<Subtask>? subtasks,
    bool? isLoading,
  }) {
    return SubtaskState(
      subtasks: subtasks ?? this.subtasks,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  int get completedCount => subtasks.where((s) => s.isCompleted).length;
  int get totalCount => subtasks.length;
  bool get hasSubtasks => subtasks.isNotEmpty;
  double get progress => totalCount > 0 ? completedCount / totalCount : 0;
}

class SubtaskCubit extends Cubit<SubtaskState> {
  final TodoLocalDatasource _datasource;
  final Uuid _uuid;
  final String todoId;

  StreamSubscription<List<Subtask>>? _subscription;

  SubtaskCubit({
    required TodoLocalDatasource datasource,
    required Uuid uuid,
    required this.todoId,
  })  : _datasource = datasource,
        _uuid = uuid,
        super(const SubtaskState()) {
    _loadSubtasks();
  }

  void _loadSubtasks() {
    emit(state.copyWith(isLoading: true));
    _subscription?.cancel();
    _subscription = _datasource.watchSubtasksForTodo(todoId).listen(
      (subtasks) {
        emit(state.copyWith(subtasks: subtasks, isLoading: false));
      },
    );
  }

  Future<void> addSubtask(String title) async {
    if (title.trim().isEmpty) return;

    final subtask = Subtask(
      id: _uuid.v4(),
      todoId: todoId,
      title: title.trim(),
      sortOrder: state.subtasks.length,
      createdAt: DateTime.now(),
    );

    await _datasource.insertSubtask(subtask);
  }

  Future<void> toggleSubtask(String subtaskId) async {
    await _datasource.toggleSubtask(subtaskId);
  }

  Future<void> deleteSubtask(String subtaskId) async {
    await _datasource.deleteSubtask(subtaskId);
  }

  Future<void> reorderSubtasks(List<String> orderedIds) async {
    await _datasource.reorderSubtasks(todoId, orderedIds);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
