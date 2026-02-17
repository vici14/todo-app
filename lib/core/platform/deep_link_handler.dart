import 'package:flutter/services.dart';

import '../../presentation/bloc/todo_bloc.dart';
import '../../presentation/bloc/todo_event.dart';

class DeepLinkHandler {
  static const MethodChannel _channel =
      MethodChannel('com.example.todoapp/deeplink');

  final TodoBloc _todoBloc;
  Function(String path)? _onNavigate;

  DeepLinkHandler(this._todoBloc);

  void setNavigationCallback(Function(String path) callback) {
    _onNavigate = callback;
  }

  void initialize() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'handleDeepLink':
        final uri = call.arguments as String;
        _processDeepLink(uri);
        break;
      case 'toggleTodo':
        final todoId = call.arguments as String;
        _todoBloc.add(TodoToggled(todoId));
        break;
    }
  }

  void _processDeepLink(String uri) {
    final parsedUri = Uri.parse(uri);

    if (parsedUri.scheme != 'todoapp') return;

    final pathSegments = parsedUri.pathSegments;
    if (pathSegments.isEmpty) {
      _onNavigate?.call('/');
      return;
    }

    if (pathSegments[0] == 'todo') {
      if (pathSegments.length >= 2) {
        final todoId = pathSegments[1];

        if (todoId == 'new') {
          _onNavigate?.call('/');
          return;
        }

        if (pathSegments.length >= 3 && pathSegments[2] == 'toggle') {
          _todoBloc.add(TodoToggled(todoId));
        }

        _onNavigate?.call('/todo/$todoId');
      }
    }
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
  }
}
