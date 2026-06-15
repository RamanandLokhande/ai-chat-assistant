class AIProvider {
  final String id;
  final String providerName;
  final String baseUrl;
  final String apiKey;
  final String model;

  const AIProvider({
    required this.id,
    required this.providerName,
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });
}