import 'package:hive/hive.dart';

part 'ai_provider_model.g.dart';

@HiveType(typeId: 2)
class AIProviderModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String providerName;

  @HiveField(2)
  String baseUrl;

  @HiveField(3)
  String apiKey;

  @HiveField(4)
  String model;

  AIProviderModel({
    required this.id,
    required this.providerName,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });
}