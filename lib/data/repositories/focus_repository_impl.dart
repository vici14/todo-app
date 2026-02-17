import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/focus_session.dart' as domain;
import '../../domain/entities/sprint.dart' as domain;
import '../../domain/repositories/focus_repository.dart';
import '../datasources/local/database.dart';

class FocusRepositoryImpl implements FocusRepository {
  final AppDatabase _database;
  final Uuid _uuid;

  FocusRepositoryImpl(this._database, this._uuid);

  // Sprint operations

  @override
  Future<domain.Sprint?> getCurrentSprint() async {
    final weekStart = domain.Sprint.currentWeekStart();
    final sprint = await _database.getSprintByWeekStart(weekStart);
    return sprint != null ? _mapSprintToDomain(sprint) : null;
  }

  @override
  Future<domain.Sprint> getOrCreateCurrentSprint() async {
    final current = await getCurrentSprint();
    if (current != null) return current;
    return createSprint();
  }

  @override
  Future<domain.Sprint> createSprint({int targetPomodoros = 20}) async {
    final now = DateTime.now();
    final weekStart = domain.Sprint.currentWeekStart();
    final sprint = SprintsCompanion(
      id: Value(_uuid.v4()),
      weekStart: Value(weekStart),
      targetPomodoros: Value(targetPomodoros),
      createdAt: Value(now),
      updatedAt: Value(now),
    );
    await _database.insertSprint(sprint);
    final created = await _database.getSprintByWeekStart(weekStart);
    return _mapSprintToDomain(created!);
  }

  @override
  Future<void> updateSprint(domain.Sprint sprint) async {
    await _database.updateSprint(
      sprint.id,
      SprintsCompanion(
        targetPomodoros: Value(sprint.targetPomodoros),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Stream<domain.Sprint?> watchCurrentSprint() {
    final weekStart = domain.Sprint.currentWeekStart();
    return _database.watchSprintByWeekStart(weekStart).map(
          (sprint) => sprint != null ? _mapSprintToDomain(sprint) : null,
        );
  }

  // Session operations

  @override
  Future<domain.FocusSession> startSession({
    String? todoId,
    required domain.FocusSessionType type,
  }) async {
    final now = DateTime.now();
    final session = FocusSessionsCompanion(
      id: Value(_uuid.v4()),
      todoId: Value(todoId),
      startedAt: Value(now),
      type: Value(type.index),
      createdAt: Value(now),
    );
    await _database.insertFocusSession(session);
    final created = await _database.getActiveSession();
    return _mapSessionToDomain(created!);
  }

  @override
  Future<void> endSession(String id) async {
    await _database.updateFocusSession(
      id,
      FocusSessionsCompanion(endedAt: Value(DateTime.now())),
    );
  }

  @override
  Future<void> cancelSession(String id) async {
    await _database.deleteFocusSession(id);
  }

  @override
  Future<domain.FocusSession?> getActiveSession() async {
    final session = await _database.getActiveSession();
    return session != null ? _mapSessionToDomain(session) : null;
  }

  @override
  Stream<domain.FocusSession?> watchActiveSession() {
    return _database.watchActiveSession().map(
          (session) => session != null ? _mapSessionToDomain(session) : null,
        );
  }

  // Analytics

  @override
  Future<int> getCompletedPomodorosForSprint(domain.Sprint sprint) async {
    return _database.countCompletedPomodorosInRange(
      sprint.weekStart,
      sprint.weekEnd,
    );
  }

  @override
  Future<int> getCompletedPomodorosToday() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    return _database.countCompletedPomodorosInRange(todayStart, todayEnd);
  }

  // Mappers

  domain.Sprint _mapSprintToDomain(Sprint sprint) {
    return domain.Sprint(
      id: sprint.id,
      weekStart: sprint.weekStart,
      targetPomodoros: sprint.targetPomodoros,
      createdAt: sprint.createdAt,
      updatedAt: sprint.updatedAt,
    );
  }

  domain.FocusSession _mapSessionToDomain(FocusSession session) {
    return domain.FocusSession(
      id: session.id,
      todoId: session.todoId,
      startedAt: session.startedAt,
      endedAt: session.endedAt,
      type: domain.FocusSessionType.values[session.type],
      createdAt: session.createdAt,
    );
  }
}
