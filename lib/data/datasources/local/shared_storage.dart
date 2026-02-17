import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/sprint.dart';
import '../../../domain/entities/todo.dart';

/// Data class for passing sprint progress to widgets.
class SprintWidgetData {
  final String weekStart;
  final int targetPomodoros;
  final int completedPomodoros;

  const SprintWidgetData({
    required this.weekStart,
    required this.targetPomodoros,
    required this.completedPomodoros,
  });

  int get progressPercent => targetPomodoros > 0
      ? ((completedPomodoros / targetPomodoros) * 100).round()
      : 0;

  Map<String, dynamic> toJson() => {
        'weekStart': weekStart,
        'targetPomodoros': targetPomodoros,
        'completedPomodoros': completedPomodoros,
        'progressPercent': progressPercent,
      };

  factory SprintWidgetData.fromSprint(Sprint sprint, int completedPomodoros) {
    return SprintWidgetData(
      weekStart: sprint.weekStart.toIso8601String(),
      targetPomodoros: sprint.targetPomodoros,
      completedPomodoros: completedPomodoros,
    );
  }
}

/// Data class for passing active focus session to widgets.
class ActiveSessionWidgetData {
  final String type; // 'work', 'shortBreak', 'longBreak'
  final int remainingSeconds;
  final String? todoId;
  final String? todoTitle;

  const ActiveSessionWidgetData({
    required this.type,
    required this.remainingSeconds,
    this.todoId,
    this.todoTitle,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'remainingSeconds': remainingSeconds,
        if (todoId != null) 'todoId': todoId,
        if (todoTitle != null) 'todoTitle': todoTitle,
      };
}

class SharedWidgetStorage {
  static const String _widgetDataKey = 'widget_todos_data';
  static const String _androidFileName = 'widget_data.json';

  static const MethodChannel _channel =
      MethodChannel('com.example.todoapp/widget');

  Future<void> updateWidgetData(
    List<Todo> todos, {
    SprintWidgetData? sprint,
    ActiveSessionWidgetData? activeSession,
  }) async {
    final data = _buildWidgetData(
      todos,
      sprint: sprint,
      activeSession: activeSession,
    );
    final jsonString = jsonEncode(data);

    if (Platform.isIOS) {
      await _writeToiOSAppGroup(jsonString);
    } else if (Platform.isAndroid) {
      await _writeToAndroidSharedFile(jsonString);
    }

    await _notifyWidgetRefresh();
  }

  Map<String, dynamic> _buildWidgetData(
    List<Todo> todos, {
    SprintWidgetData? sprint,
    ActiveSessionWidgetData? activeSession,
  }) {
    final pendingTodos =
        todos.where((t) => !t.isCompleted).take(5).toList();
    final completedCount = todos.where((t) => t.isCompleted).length;

    return {
      'version': 2,
      'lastUpdated': DateTime.now().toIso8601String(),
      'todos': pendingTodos
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'isCompleted': t.isCompleted,
                'priority': t.priority,
                'createdAt': t.createdAt.toIso8601String(),
                'dueDate': t.dueDate?.toIso8601String(),
              })
          .toList(),
      'stats': {
        'totalCount': todos.length,
        'completedCount': completedCount,
        'pendingCount': todos.length - completedCount,
      },
      if (sprint != null) 'sprint': sprint.toJson(),
      if (activeSession != null) 'activeSession': activeSession.toJson(),
    };
  }

  Future<void> _writeToiOSAppGroup(String jsonString) async {
    try {
      await _channel.invokeMethod('writeToAppGroup', {
        'key': _widgetDataKey,
        'value': jsonString,
      });
    } on PlatformException catch (e) {
      developer.log('Failed to write to iOS App Group: ${e.message}');
    }
  }

  Future<void> _writeToAndroidSharedFile(String jsonString) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_androidFileName');
      await file.writeAsString(jsonString);

      await _channel.invokeMethod('writeToSharedPrefs', {
        'key': _widgetDataKey,
        'value': jsonString,
      });
    } catch (e) {
      developer.log('Failed to write to Android shared file: $e');
    }
  }

  Future<void> _notifyWidgetRefresh() async {
    try {
      await _channel.invokeMethod('refreshWidget');
    } on PlatformException catch (e) {
      developer.log('Failed to refresh widget: ${e.message}');
    }
  }
}
