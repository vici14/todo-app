import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/platform/deep_link_handler.dart';
import 'core/theme/theme.dart';
import 'presentation/bloc/focus/focus_bloc.dart';
import 'presentation/bloc/habit/habit_bloc.dart';
import 'presentation/bloc/habit/habit_event.dart';
import 'presentation/bloc/settings_bloc.dart';
import 'presentation/bloc/settings_event.dart';
import 'presentation/bloc/settings_state.dart';
import 'presentation/bloc/todo_bloc.dart';
import 'presentation/bloc/todo_event.dart';
import 'presentation/pages/archive_page.dart';
import 'presentation/pages/focus_timer_page.dart';
import 'presentation/pages/habit_edit_page.dart';
import 'presentation/pages/habits_page.dart';
import 'presentation/pages/main_shell.dart';
import 'presentation/pages/settings_page.dart';
import 'presentation/pages/todo_detail_page.dart';
import 'presentation/pages/todo_edit_page.dart';

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final TodoBloc _todoBloc;
  late final SettingsBloc _settingsBloc;
  late final FocusBloc _focusBloc;
  late final HabitBloc _habitBloc;
  late final DeepLinkHandler _deepLinkHandler;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _todoBloc = getIt<TodoBloc>();
    _settingsBloc = getIt<SettingsBloc>()..add(const SettingsLoaded());
    _focusBloc = getIt<FocusBloc>();
    _habitBloc = getIt<HabitBloc>()..add(const HabitsLoaded());
    _deepLinkHandler = DeepLinkHandler(_todoBloc, _focusBloc);

    _router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const MainShell(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsPage(),
        ),
        GoRoute(
          path: '/archive',
          builder: (context, state) => const ArchivePage(),
        ),
        GoRoute(
          path: '/focus',
          builder: (context, state) => const FocusTimerPage(),
        ),
        GoRoute(
          path: '/habits',
          builder: (context, state) => const HabitsPage(),
        ),
        GoRoute(
          path: '/habits/:id',
          builder: (context, state) {
            final habitId = state.pathParameters['id']!;
            return HabitEditPage(habitId: habitId);
          },
        ),
        GoRoute(
          path: '/todo/:id',
          builder: (context, state) {
            final todoId = state.pathParameters['id']!;
            return TodoDetailPage(todoId: todoId);
          },
        ),
        GoRoute(
          path: '/todo/:id/edit',
          builder: (context, state) {
            final todoId = state.pathParameters['id']!;
            return TodoEditPage(todoId: todoId);
          },
        ),
      ],
    );

    _deepLinkHandler.setNavigationCallback((path) {
      _router.go(path);
    });
    _deepLinkHandler.initialize();

    _todoBloc.add(const TodosLoaded());
  }

  @override
  void dispose() {
    _deepLinkHandler.dispose();
    _todoBloc.close();
    _focusBloc.close();
    _habitBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _todoBloc),
        BlocProvider.value(value: _settingsBloc),
        BlocProvider.value(value: _focusBloc),
        BlocProvider.value(value: _habitBloc),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          return MaterialApp.router(
            title: 'Todo App',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settingsState.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
