import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class GetTodos {
  final TodoRepository _repository;

  GetTodos(this._repository);

  Future<List<Todo>> call() async {
    return _repository.getTodos();
  }

  Stream<List<Todo>> watch() {
    return _repository.watchTodos();
  }
}
