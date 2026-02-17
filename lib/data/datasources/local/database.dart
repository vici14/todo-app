import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class Todos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get priority => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Todos])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  Stream<List<Todo>> watchAllTodos() {
    return (select(todos)..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<Todo>> getAllTodos() {
    return (select(todos)..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<Todo?> getTodoById(String id) {
    return (select(todos)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertTodo(TodosCompanion todo) {
    return into(todos).insert(todo, mode: InsertMode.insertOrReplace);
  }

  Future<void> updateTodo(String id, TodosCompanion todo) {
    return (update(todos)..where((t) => t.id.equals(id))).write(todo);
  }

  Future<void> deleteTodoById(String id) {
    return (delete(todos)..where((t) => t.id.equals(id))).go();
  }

  Future<void> toggleTodoCompletion(String id) async {
    final todo = await getTodoById(id);
    if (todo != null) {
      await updateTodo(
        id,
        TodosCompanion(
          isCompleted: Value(!todo.isCompleted),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'todos.db'));
    return NativeDatabase.createInBackground(file);
  });
}
