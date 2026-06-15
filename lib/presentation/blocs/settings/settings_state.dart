import 'package:equatable/equatable.dart';

class SettingsState
    extends Equatable {

  final String providerName;
  final String baseUrl;
  final String apiKey;
  final String model;

  const SettingsState({
    this.providerName = '',
    this.baseUrl = '',
    this.apiKey = '',
    this.model = '',
  });

  @override
  List<Object?> get props => [
        providerName,
        baseUrl,
        apiKey,
        model,
      ];
}