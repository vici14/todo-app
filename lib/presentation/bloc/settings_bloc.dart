import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/local/settings_storage.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsStorage _storage;

  SettingsBloc(this._storage) : super(const SettingsState()) {
    on<SettingsLoaded>(_onLoaded);
    on<ThemeModeChanged>(_onThemeModeChanged);
  }

  void _onLoaded(SettingsLoaded event, Emitter<SettingsState> emit) {
    final themeMode = _storage.getThemeMode();
    emit(state.copyWith(themeMode: themeMode));
  }

  Future<void> _onThemeModeChanged(
    ThemeModeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _storage.setThemeMode(event.themeMode);
    emit(state.copyWith(themeMode: event.themeMode));
  }
}
