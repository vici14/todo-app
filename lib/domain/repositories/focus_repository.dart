import '../entities/focus_session.dart';
import '../entities/sprint.dart';

/// Abstract interface for focus/pomodoro data operations.
abstract class FocusRepository {
  // Sprint operations
  Future<Sprint?> getCurrentSprint();
  Future<Sprint> getOrCreateCurrentSprint();
  Future<Sprint> createSprint({int targetPomodoros = 20});
  Future<void> updateSprint(Sprint sprint);
  Stream<Sprint?> watchCurrentSprint();

  // Session operations
  Future<FocusSession> startSession({
    String? todoId,
    required FocusSessionType type,
  });
  Future<void> endSession(String id);
  Future<void> cancelSession(String id);
  Future<FocusSession?> getActiveSession();
  Stream<FocusSession?> watchActiveSession();

  // Analytics
  Future<int> getCompletedPomodorosForSprint(Sprint sprint);
  Future<int> getCompletedPomodorosToday();
}
