import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc
    extends Bloc<
        SettingsEvent,
        SettingsState> {

  SettingsBloc()
      : super(
          const SettingsState(),
        ) {

    on<LoadSettings>(
      _onLoadSettings,
    );

    on<SaveSettings>(
      _onSaveSettings,
    );
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {

    final prefs =
        await SharedPreferences
            .getInstance();

    emit(
      SettingsState(
        providerName:
            prefs.getString(
                  'providerName',
                ) ??
                '',
        baseUrl:
            prefs.getString(
                  'baseUrl',
                ) ??
                '',
        apiKey:
            prefs.getString(
                  'apiKey',
                ) ??
                '',
        model:
            prefs.getString(
                  'model',
                ) ??
                '',
      ),
    );
  }

  Future<void> _onSaveSettings(
    SaveSettings event,
    Emitter<SettingsState> emit,
  ) async {

    final prefs =
        await SharedPreferences
            .getInstance();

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

    add(
      LoadSettings(),
    );
  }
}