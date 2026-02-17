import 'package:flutter/services.dart';

import '../../presentation/bloc/focus/focus_bloc.dart';
import '../../presentation/bloc/focus/focus_event.dart';
import '../../presentation/bloc/todo_bloc.dart';
import '../../presentation/bloc/todo_event.dart';

class DeepLinkHandler {
  static const MethodChannel _channel =
      MethodChannel('com.example.todoapp/deeplink');

  final TodoBloc _todoBloc;
  final FocusBloc _focusBloc;
  Function(String path)? _onNavigate;

  DeepLinkHandler(this._todoBloc, this._focusBloc);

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

    switch (pathSegments[0]) {
      case 'todo':
        _handleTodoRoute(pathSegments);
      case 'focus':
        _handleFocusRoute(pathSegments, parsedUri.queryParameters);
    }
  }

  void _handleTodoRoute(List<String> pathSegments) {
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

  void _handleFocusRoute(
    List<String> pathSegments,
    Map<String, String> queryParams,
  ) {
    if (pathSegments.length == 1) {
      // todoapp://focus - just navigate
      _onNavigate?.call('/focus');
      return;
    }

    final action = pathSegments[1];
    switch (action) {
      case 'start':
        final todoId = queryParams['todoId'];
        _focusBloc.add(FocusSessionStarted(todoId: todoId));
      case 'pause':
        _focusBloc.add(const FocusSessionPaused());
      case 'stop':
        _focusBloc.add(const FocusSessionCancelled());
    }

    _onNavigate?.call('/focus');
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
  }
}
