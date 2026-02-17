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
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  IntColumn get estimatedPomodoros => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class Subtasks extends Table {
  TextColumn get id => text()();
  TextColumn get todoId => text().references(Todos, #id)();
  TextColumn get title => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Sprints extends Table {
  TextColumn get id => text()();
  DateTimeColumn get weekStart => dateTime()();
  IntColumn get targetPomodoros => integer().withDefault(const Constant(20))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get todoId => text().nullable().references(Todos, #id)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get type => integer()(); // FocusSessionType index
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  IntColumn get weeklyTarget => integer().withDefault(const Constant(3))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class HabitCompletions extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text().references(Habits, #id)();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Todos, Subtasks, Sprints, FocusSessions, Habits, HabitCompletions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.createTable(subtasks);
          }
          if (from < 3) {
            await migrator.addColumn(todos, todos.isArchived);
            await migrator.addColumn(todos, todos.archivedAt);
          }
          if (from < 4) {
            await migrator.addColumn(todos, todos.estimatedPomodoros);
            await migrator.createTable(sprints);
            await migrator.createTable(focusSessions);
          }
          if (from < 5) {
            await migrator.createTable(habits);
            await migrator.createTable(habitCompletions);
          }
        },
      );

  // Todo operations - excludes archived by default
  Stream<List<Todo>> watchAllTodos() {
    return (select(todos)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<Todo>> getAllTodos() {
    return (select(todos)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  // Archived todos
  Stream<List<Todo>> watchArchivedTodos() {
    return (select(todos)
          ..where((t) => t.isArchived.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.archivedAt)]))
        .watch();
  }

  Future<List<Todo>> getArchivedTodos() {
    return (select(todos)
          ..where((t) => t.isArchived.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.archivedAt)]))
        .get();
  }

  Future<int> getArchivedCount() async {
    final query = selectOnly(todos)
      ..addColumns([todos.id.count()])
      ..where(todos.isArchived.equals(true));
    final result = await query.getSingle();
    return result.read(todos.id.count()) ?? 0;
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

  Future<void> deleteTodoById(String id) async {
    await (delete(subtasks)..where((s) => s.todoId.equals(id))).go();
    await (delete(todos)..where((t) => t.id.equals(id))).go();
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

  Future<void> archiveTodo(String id) async {
    await updateTodo(
      id,
      TodosCompanion(
        isArchived: const Value(true),
        archivedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> restoreTodo(String id) async {
    await updateTodo(
      id,
      TodosCompanion(
        isArchived: const Value(false),
        archivedAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // Subtask operations
  Future<List<Subtask>> getSubtasksForTodo(String todoId) {
    return (select(subtasks)
          ..where((s) => s.todoId.equals(todoId))
          ..orderBy([(s) => OrderingTerm.asc(s.sortOrder)]))
        .get();
  }

  Stream<List<Subtask>> watchSubtasksForTodo(String todoId) {
    return (select(subtasks)
          ..where((s) => s.todoId.equals(todoId))
          ..orderBy([(s) => OrderingTerm.asc(s.sortOrder)]))
        .watch();
  }

  Future<void> insertSubtask(SubtasksCompanion subtask) {
    return into(subtasks).insert(subtask);
  }

  Future<void> updateSubtask(String id, SubtasksCompanion subtask) {
    return (update(subtasks)..where((s) => s.id.equals(id))).write(subtask);
  }

  Future<void> deleteSubtask(String id) {
    return (delete(subtasks)..where((s) => s.id.equals(id))).go();
  }

  Future<void> toggleSubtaskCompletion(String id) async {
    final subtask =
        await (select(subtasks)..where((s) => s.id.equals(id))).getSingleOrNull();
    if (subtask != null) {
      await updateSubtask(
        id,
        SubtasksCompanion(isCompleted: Value(!subtask.isCompleted)),
      );
    }
  }

  Future<void> reorderSubtasks(String todoId, List<String> orderedIds) async {
    await transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await updateSubtask(
          orderedIds[i],
          SubtasksCompanion(sortOrder: Value(i)),
        );
      }
    });
  }

  // Sprint operations
  Future<Sprint?> getSprintByWeekStart(DateTime weekStart) {
    return (select(sprints)..where((s) => s.weekStart.equals(weekStart)))
        .getSingleOrNull();
  }

  Stream<Sprint?> watchSprintByWeekStart(DateTime weekStart) {
    return (select(sprints)..where((s) => s.weekStart.equals(weekStart)))
        .watchSingleOrNull();
  }

  Future<void> insertSprint(SprintsCompanion sprint) {
    return into(sprints).insert(sprint, mode: InsertMode.insertOrReplace);
  }

  Future<void> updateSprint(String id, SprintsCompanion sprint) {
    return (update(sprints)..where((s) => s.id.equals(id))).write(sprint);
  }

  // Focus session operations
  Future<FocusSession?> getActiveSession() {
    return (select(focusSessions)..where((s) => s.endedAt.isNull()))
        .getSingleOrNull();
  }

  Stream<FocusSession?> watchActiveSession() {
    return (select(focusSessions)..where((s) => s.endedAt.isNull()))
        .watchSingleOrNull();
  }

  Future<void> insertFocusSession(FocusSessionsCompanion session) {
    return into(focusSessions).insert(session);
  }

  Future<void> updateFocusSession(String id, FocusSessionsCompanion session) {
    return (update(focusSessions)..where((s) => s.id.equals(id))).write(session);
  }

  Future<void> deleteFocusSession(String id) {
    return (delete(focusSessions)..where((s) => s.id.equals(id))).go();
  }

  Future<List<FocusSession>> getSessionsInRange(DateTime start, DateTime end) {
    return (select(focusSessions)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(start) &
              s.startedAt.isSmallerThanValue(end))
          ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
        .get();
  }

  Future<int> countCompletedPomodorosInRange(DateTime start, DateTime end) async {
    final sessions = await (select(focusSessions)
          ..where((s) =>
              s.startedAt.isBiggerOrEqualValue(start) &
              s.startedAt.isSmallerThanValue(end) &
              s.type.equals(0) & // FocusSessionType.work
              s.endedAt.isNotNull()))
        .get();
    return sessions.length;
  }

  // Habit operations
  Future<List<Habit>> getHabits({bool includeArchived = false}) {
    final query = select(habits);
    if (!includeArchived) {
      query.where((h) => h.isArchived.equals(false));
    }
    query.orderBy([(h) => OrderingTerm.asc(h.createdAt)]);
    return query.get();
  }

  Stream<List<Habit>> watchHabits({bool includeArchived = false}) {
    final query = select(habits);
    if (!includeArchived) {
      query.where((h) => h.isArchived.equals(false));
    }
    query.orderBy([(h) => OrderingTerm.asc(h.createdAt)]);
    return query.watch();
  }

  Future<Habit?> getHabitById(String id) {
    return (select(habits)..where((h) => h.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertHabit(HabitsCompanion habit) {
    return into(habits).insert(habit);
  }

  Future<void> updateHabit(String id, HabitsCompanion habit) {
    return (update(habits)..where((h) => h.id.equals(id))).write(habit);
  }

  Future<void> archiveHabit(String id) async {
    await updateHabit(
      id,
      HabitsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // HabitCompletion operations
  Future<List<HabitCompletion>> getCompletionsForHabit(
    String habitId, {
    DateTime? from,
    DateTime? to,
  }) {
    final query = select(habitCompletions)..where((c) => c.habitId.equals(habitId));
    if (from != null) {
      query.where((c) => c.completedAt.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where((c) => c.completedAt.isSmallerThanValue(to));
    }
    query.orderBy([(c) => OrderingTerm.desc(c.completedAt)]);
    return query.get();
  }

  Future<int> countCompletionsInRange(String habitId, DateTime start, DateTime end) async {
    final completions = await (select(habitCompletions)
          ..where((c) =>
              c.habitId.equals(habitId) &
              c.completedAt.isBiggerOrEqualValue(start) &
              c.completedAt.isSmallerThanValue(end)))
        .get();
    return completions.length;
  }

  Future<void> insertHabitCompletion(HabitCompletionsCompanion completion) {
    return into(habitCompletions).insert(completion);
  }

  Future<void> deleteHabitCompletion(String id) {
    return (delete(habitCompletions)..where((c) => c.id.equals(id))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'todos.db'));
    return NativeDatabase.createInBackground(file);
  });
}
