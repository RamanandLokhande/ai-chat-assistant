import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc
    extends Bloc<SettingsEvent, SettingsState> {

  SettingsBloc() : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<SaveSettings>(_onSaveSettings);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());

    try {
      final prefs =
          await SharedPreferences.getInstance();

      emit(
        SettingsLoaded(
          providerName:
              prefs.getString('providerName') ?? '',
          baseUrl:
              prefs.getString('baseUrl') ?? '',
          apiKey:
              prefs.getString('apiKey') ?? '',
          model:
              prefs.getString('model') ?? '',
        ),
      );
    } catch (e) {
      emit(
        SettingsError(
          'Failed to load settings: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onSaveSettings(
    SaveSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());

    try {
      final prefs =
          await SharedPreferences.getInstance();

      await prefs.setString(
        'providerName',
        event.providerName,
      );
      await prefs.setString(
        'baseUrl',
        event.baseUrl,
      );
      await prefs.setString(
        'apiKey',
        event.apiKey,
      );
      await prefs.setString(
        'model',
        event.model,
      );

      emit(
        SettingsLoaded(
          providerName: event.providerName,
          baseUrl: event.baseUrl,
          apiKey: event.apiKey,
          model: event.model,
        ),
      );
    } catch (e) {
      emit(
        SettingsError(
          'Failed to save settings: ${e.toString()}',
        ),
      );
    }
  }
}