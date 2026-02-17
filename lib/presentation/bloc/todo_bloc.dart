import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/todo.dart';
import '../../domain/usecases/add_todo.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/get_todos.dart';
import '../../domain/usecases/toggle_todo.dart';
import '../../domain/usecases/update_todo.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodos _getTodos;
  final AddTodo _addTodo;
  final UpdateTodo _updateTodo;
  final ToggleTodo _toggleTodo;
  final DeleteTodo _deleteTodo;

  StreamSubscription<List<Todo>>? _todosSubscription;

  TodoBloc({
    required GetTodos getTodos,
    required AddTodo addTodo,
    required UpdateTodo updateTodo,
    required ToggleTodo toggleTodo,
    required DeleteTodo deleteTodo,
  })  : _getTodos = getTodos,
        _addTodo = addTodo,
        _updateTodo = updateTodo,
        _toggleTodo = toggleTodo,
        _deleteTodo = deleteTodo,
        super(const TodoState()) {
    on<TodosLoaded>(_onTodosLoaded);
    on<TodoAdded>(_onTodoAdded);
    on<TodoUpdated>(_onTodoUpdated);
    on<TodoToggled>(_onTodoToggled);
    on<TodoDeleted>(_onTodoDeleted);
    on<TodosUpdatedFromStream>(_onTodosUpdatedFromStream);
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
