import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

abstract class AIRemoteDataSource {
  Future<String> sendMessage({
    required String baseUrl,
    required String apiKey,
    required String model,
    required List<Map<String, String>> messages,
  });
}

class AIRemoteDataSourceImpl
    implements AIRemoteDataSource {

  @override
  Future<String> sendMessage({
    required String baseUrl,
    required String apiKey,
    required String model,
    required List<Map<String, String>> messages,
  }) async {
    if (apiKey.trim().isEmpty) {
      throw Exception(
        'API key is not configured. '
        'Please go to Settings and enter your API key.',
      );
    }

    if (baseUrl.trim().isEmpty) {
      throw Exception(
        'Base URL is not configured. '
        'Please go to Settings and enter the provider base URL.',
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': model,
              'messages': messages,
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception(
                'Request timed out. '
                'Please check your internet connection and try again.',
              );
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content =
            data['choices']?[0]?['message']?['content'];

        if (content == null || content is! String) {
          throw Exception(
            'Received an unexpected response from the AI provider.',
          );
        }

        return content;
      } else if (response.statusCode == 401) {
        throw Exception(
          'Authentication failed. '
          'Please check your API key in Settings.',
        );
      } else if (response.statusCode == 429) {
        throw Exception(
          'Rate limit exceeded. '
          'Please wait a moment before sending another message.',
        );
      } else if (response.statusCode == 400) {
        throw Exception(
          'Bad request. '
          'Please verify your model name in Settings.',
        );
      } else {
        throw Exception(
          'API error (${response.statusCode}). '
          'Please try again later.',
        );
      }
    } on SocketException {
      throw Exception(
        'No internet connection. '
        'Your conversations are still available offline.',
      );
    } on FormatException {
      throw Exception(
        'Could not parse the API response. '
        'The provider may have returned an unexpected format.',
      );
    }
  }
}