import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/add_todo.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/get_todos.dart';
import '../../domain/usecases/toggle_todo.dart';
import '../../domain/usecases/update_todo.dart';
import '../../domain/value_objects/todo_filter.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodos _getTodos;
  final AddTodo _addTodo;
  final UpdateTodo _updateTodo;
  final ToggleTodo _toggleTodo;
  final DeleteTodo _deleteTodo;
  final TodoRepository _repository;

  StreamSubscription<List<Todo>>? _todosSubscription;

  TodoBloc({
    required GetTodos getTodos,
    required AddTodo addTodo,
    required UpdateTodo updateTodo,
    required ToggleTodo toggleTodo,
    required DeleteTodo deleteTodo,
    required TodoRepository repository,
  })  : _getTodos = getTodos,
        _addTodo = addTodo,
        _updateTodo = updateTodo,
        _toggleTodo = toggleTodo,
        _deleteTodo = deleteTodo,
        _repository = repository,
        super(const TodoState()) {
    on<TodosLoaded>(_onTodosLoaded);
    on<TodoAdded>(_onTodoAdded);
    on<TodoUpdated>(_onTodoUpdated);
    on<TodoToggled>(_onTodoToggled);
    on<TodoDeleted>(_onTodoDeleted);
    on<TodosUpdatedFromStream>(_onTodosUpdatedFromStream);
    on<TodoSearchChanged>(_onSearchChanged);
    on<TodoFilterChanged>(_onFilterChanged);
    on<TodoFilterCleared>(_onFilterCleared);
    on<TodoSortChanged>(_onSortChanged);
    on<TodoDeleteUndone>(_onDeleteUndone);
    on<TodoCompletedSectionToggled>(_onCompletedSectionToggled);
    on<TodoDuplicated>(_onTodoDuplicated);
    on<TodoArchived>(_onTodoArchived);
    on<TodoRestored>(_onTodoRestored);
    on<TodoPermanentlyDeleted>(_onTodoPermanentlyDeleted);
  }

  Future<void> _onTodosLoaded(
    TodosLoaded event,
    Emitter<TodoState> emit,
  ) async {
    emit(state.copyWith(status: TodoStatus.loading));

    await _todosSubscription?.cancel();
    _todosSubscription = _getTodos.watch().listen(
      (todos) {
        add(const TodosUpdatedFromStream());
      },
    );

    try {
      final todos = await _getTodos();
      emit(state.copyWith(
        status: TodoStatus.success,
        todos: todos,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodosUpdatedFromStream(
    TodosUpdatedFromStream event,
    Emitter<TodoState> emit,
  ) async {
    try {
      final todos = await _getTodos();
      emit(state.copyWith(todos: todos));
    } catch (e) {
      // Silently handle stream update errors
    }
  }

  Future<void> _onTodoAdded(
    TodoAdded event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _addTodo(
        title: event.title,
        description: event.description,
        priority: event.priority,
        dueDate: event.dueDate,
        estimatedPomodoros: event.estimatedPomodoros,
      );
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodoUpdated(
    TodoUpdated event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _updateTodo(
        id: event.id,
        title: event.title,
        description: event.description,
        priority: event.priority,
        dueDate: event.dueDate,
        estimatedPomodoros: event.estimatedPomodoros,
      );
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodoToggled(
    TodoToggled event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _toggleTodo(event.id);
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodoDeleted(
    TodoDeleted event,
    Emitter<TodoState> emit,
  ) async {
    // Store the todo before deleting for undo
    final todoToDelete = state.todos.where((t) => t.id == event.id).firstOrNull;

    try {
      await _deleteTodo(event.id);
      if (todoToDelete != null) {
        emit(state.copyWith(recentlyDeletedTodo: todoToDelete));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteUndone(
    TodoDeleteUndone event,
    Emitter<TodoState> emit,
  ) async {
    final todo = state.recentlyDeletedTodo;
    if (todo == null) return;

    emit(state.copyWith(clearRecentlyDeleted: true));

    try {
      // Re-add the todo with its original data
      await _addTodo(
        title: todo.title,
        description: todo.description,
        priority: todo.priority,
        dueDate: todo.dueDate,
      );
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onSearchChanged(
    TodoSearchChanged event,
    Emitter<TodoState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onFilterChanged(
    TodoFilterChanged event,
    Emitter<TodoState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onFilterCleared(
    TodoFilterCleared event,
    Emitter<TodoState> emit,
  ) {
    emit(state.copyWith(filter: const TodoFilter()));
  }

  void _onSortChanged(
    TodoSortChanged event,
    Emitter<TodoState> emit,
  ) {
    emit(state.copyWith(sort: event.sort));
  }

  void _onCompletedSectionToggled(
    TodoCompletedSectionToggled event,
    Emitter<TodoState> emit,
  ) {
    emit(state.copyWith(
      isCompletedSectionCollapsed: !state.isCompletedSectionCollapsed,
    ));
  }

  Future<void> _onTodoDuplicated(
    TodoDuplicated event,
    Emitter<TodoState> emit,
  ) async {
    final source = state.todos.where((t) => t.id == event.sourceId).firstOrNull;
    if (source == null) return;

    try {
      // Create copy with "(copy)" suffix, no due date, not completed
      final newTodo = await _addTodo(
        title: '${source.title} (copy)',
        description: source.description,
        priority: source.priority,
        dueDate: null, // Clear due date for the copy
      );

      emit(state.copyWith(duplicatedTodoId: newTodo.id));
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodoArchived(
    TodoArchived event,
    Emitter<TodoState> emit,
  ) async {
    // Store the todo before archiving for undo
    final todoToArchive = state.todos.where((t) => t.id == event.id).firstOrNull;

    try {
      await _repository.archiveTodo(event.id);
      if (todoToArchive != null) {
        emit(state.copyWith(recentlyDeletedTodo: todoToArchive));
      }
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodoRestored(
    TodoRestored event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _repository.restoreTodo(event.id);
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onTodoPermanentlyDeleted(
    TodoPermanentlyDeleted event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _deleteTodo(event.id);
    } catch (e) {
      emit(state.copyWith(
        status: TodoStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() {
    _todosSubscription?.cancel();
    return super.close();
  }
}
