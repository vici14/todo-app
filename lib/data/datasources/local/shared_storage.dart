import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/todo.dart';

class SharedWidgetStorage {
  static const String _widgetDataKey = 'widget_todos_data';
  static const String _androidFileName = 'widget_data.json';

  static const MethodChannel _channel =
      MethodChannel('com.example.todoapp/widget');

  Future<void> updateWidgetData(List<Todo> todos) async {
    final data = _buildWidgetData(todos);
    final jsonString = jsonEncode(data);

    if (Platform.isIOS) {
      await _writeToiOSAppGroup(jsonString);
    } else if (Platform.isAndroid) {
      await _writeToAndroidSharedFile(jsonString);
    }

    await _notifyWidgetRefresh();
  }

  Map<String, dynamic> _buildWidgetData(List<Todo> todos) {
    final pendingTodos =
        todos.where((t) => !t.isCompleted).take(5).toList();
    final completedCount = todos.where((t) => t.isCompleted).length;

    return {
      'version': 1,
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
