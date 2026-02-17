import '../repositories/todo_repository.dart';

class SyncTodos {
  final TodoRepository _repository;

  SyncTodos(this._repository);

  Future<void> call() async {
    await _repository.syncWithCloud();
  }
}
