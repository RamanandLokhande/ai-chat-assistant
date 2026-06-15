import 'package:equatable/equatable.dart';

abstract class SettingsEvent
    extends Equatable {

  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings
    extends SettingsEvent {}

class SaveSettings
    extends SettingsEvent {

  final String providerName;
  final String baseUrl;
  final String apiKey;
  final String model;

  const SaveSettings({
    required this.providerName,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });
}