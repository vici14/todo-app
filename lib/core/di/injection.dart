import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/local/database.dart';
import '../../data/datasources/local/settings_storage.dart';
import '../../data/datasources/local/shared_storage.dart';
import '../../data/datasources/local/todo_local_datasource.dart';
import '../../data/datasources/remote/todo_remote_datasource.dart';
import '../../data/repositories/focus_repository_impl.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/focus_repository.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/add_todo.dart';
import '../../domain/usecases/delete_todo.dart';
import '../../domain/usecases/get_todos.dart';
import '../../domain/usecases/sync_todos.dart';
import '../../domain/usecases/toggle_todo.dart';
import '../../domain/usecases/update_todo.dart';
import '../../presentation/bloc/focus/focus_bloc.dart';
import '../../presentation/bloc/habit/habit_bloc.dart';
import '../../presentation/bloc/settings_bloc.dart';
import '../../presentation/bloc/todo_bloc.dart';
import '../config/supabase_config.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  getIt.registerLazySingleton<Uuid>(() => const Uuid());

  // SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  // Settings
  getIt.registerLazySingleton<SettingsStorage>(
    () => SettingsStorage(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<SettingsBloc>(
    () => SettingsBloc(getIt<SettingsStorage>()),
  );

  // Database
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Datasources - Local
  getIt.registerLazySingleton<TodoLocalDatasource>(
    () => TodoLocalDatasource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SharedWidgetStorage>(
    () => SharedWidgetStorage(),
  );

  // Datasources - Remote (optional, depends on Supabase config)
  TodoRemoteDatasource? remoteDatasource;
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
    remoteDatasource = TodoRemoteDatasource(Supabase.instance.client);
    getIt.registerLazySingleton<TodoRemoteDatasource>(() => remoteDatasource!);
  }

  // Repositories
  final repository = TodoRepositoryImpl(
    getIt<TodoLocalDatasource>(),
    getIt<SharedWidgetStorage>(),
    remoteDatasource: remoteDatasource,
  );
  repository.initialize();
  getIt.registerLazySingleton<TodoRepository>(() => repository);
  getIt.registerLazySingleton<TodoRepositoryImpl>(() => repository);

  getIt.registerLazySingleton<FocusRepository>(
    () => FocusRepositoryImpl(getIt<AppDatabase>(), getIt<Uuid>()),
  );

  getIt.registerLazySingleton<HabitRepository>(
    () => HabitRepositoryImpl(getIt<AppDatabase>(), getIt<Uuid>()),
  );

  // Use Cases
  getIt.registerLazySingleton<GetTodos>(
    () => GetTodos(getIt<TodoRepository>()),
  );
  getIt.registerLazySingleton<AddTodo>(
    () => AddTodo(getIt<TodoRepository>(), getIt<Uuid>()),
  );
  getIt.registerLazySingleton<ToggleTodo>(
    () => ToggleTodo(getIt<TodoRepository>()),
  );
  getIt.registerLazySingleton<DeleteTodo>(
    () => DeleteTodo(getIt<TodoRepository>()),
  );
  getIt.registerLazySingleton<UpdateTodo>(
    () => UpdateTodo(getIt<TodoRepository>()),
  );
  getIt.registerLazySingleton<SyncTodos>(
    () => SyncTodos(getIt<TodoRepository>()),
  );

  // BLoC
  getIt.registerFactory<TodoBloc>(
    () => TodoBloc(
      getTodos: getIt<GetTodos>(),
      addTodo: getIt<AddTodo>(),
      updateTodo: getIt<UpdateTodo>(),
      toggleTodo: getIt<ToggleTodo>(),
      deleteTodo: getIt<DeleteTodo>(),
      repository: getIt<TodoRepository>(),
    ),
  );

  getIt.registerFactory<FocusBloc>(
    () => FocusBloc(
      focusRepository: getIt<FocusRepository>(),
      todoRepository: getIt<TodoRepository>(),
      widgetStorage: getIt<SharedWidgetStorage>(),
    ),
  );

  getIt.registerFactory<HabitBloc>(
    () => HabitBloc(habitRepository: getIt<HabitRepository>()),
  );
}
