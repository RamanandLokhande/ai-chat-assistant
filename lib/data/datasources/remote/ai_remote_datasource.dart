import 'dart:convert';

import 'package:http/http.dart'
    as http;

abstract class AIRemoteDataSource {
  Future<String> sendMessage({
    required String baseUrl,
    required String apiKey,
    required String model,
    required String prompt,
  });
}

class AIRemoteDataSourceImpl
    implements AIRemoteDataSource {

  @override
  Future<String> sendMessage({
    required String baseUrl,
    required String apiKey,
    required String model,
    required String prompt,
  }) async {

    final response =
        await http.post(
      Uri.parse(
        '$baseUrl/chat/completions',
      ),
      headers: {
        'Content-Type':
            'application/json',
        'Authorization':
            'Bearer $apiKey',
      },
      body: jsonEncode(
        {
          'model': model,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        },
      ),
    );

    if (response.statusCode == 200) {

      final data =
          jsonDecode(
        response.body,
      );

      return data['choices'][0]
          ['message']['content'];

    } else {

      throw Exception(
        'API Error: ${response.statusCode}',
      );
    }
  }
}