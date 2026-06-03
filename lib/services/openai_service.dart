import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env_config.dart';

class OpenAIService {
  OpenAIService({http.Client? client}) : _client = client ?? http.Client();

  static const model = 'gpt-4.1-mini';
  static const _baseUrl = 'https://api.openai.com/v1/chat/completions';

  final http.Client _client;

  bool get isConfigured => EnvConfig.hasOpenAiKey;

  Future<String> chatCompletion({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    final apiKey = EnvConfig.openAiApiKey;
    if (apiKey.isEmpty) {
      throw OpenAIException(
        'OPENAI_API_KEY is missing. Add it to your .env file.',
      );
    }

    final response = await _client.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'model': model,
        'temperature': 0.2,
        'response_format': {'type': 'json_object'},
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userPrompt},
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw OpenAIException(
        'OpenAI API error (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = json.decode(response.body) as Map<String, dynamic>;
    final choices = decoded['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw OpenAIException('OpenAI returned no choices.');
    }

    final message = choices.first['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    if (content == null || content.isEmpty) {
      throw OpenAIException('OpenAI returned empty content.');
    }

    return content;
  }

  void dispose() => _client.close();
}

class OpenAIException implements Exception {
  OpenAIException(this.message);
  final String message;

  @override
  String toString() => message;
}
