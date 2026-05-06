import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AiBreakdownResponse {
  AiBreakdownResponse({
    required this.responseId,
    required this.json,
  });

  final String responseId;
  final Map<String, dynamic> json;
}

class AiAssistantService {
  AiAssistantService({
    http.Client? client,
    String model = 'gpt-4.1-mini',
    String instructionsAssetPath = 'assets/ai_instructions.txt',
  })  : _client = client ?? http.Client(),
        _model = model,
        _instructionsAssetPath = instructionsAssetPath;

  final http.Client _client;
  final String _model;
  final String _instructionsAssetPath;

  static const _endpoint = 'https://api.openai.com/v1/responses';

  String _requireApiKey() {
    final key = dotenv.env['OPENAI_API_KEY'];
    if (key == null || key.trim().isEmpty) {
      throw StateError(
        'Missing OPENAI_API_KEY. Put it in .env (see .env).',
      );
    }
    return key.trim();
  }


  Future<AiBreakdownResponse> transformBriefToTasks({
    required String briefText,
    String? previousResponseId,
  }) async {
    try {
      final apiKey = _requireApiKey();
      final instructions = await rootBundle.loadString(_instructionsAssetPath);

      final schema = <String, dynamic>{
        'name': 'developer_ticket_breakdown',
        'schema': {
          'type': 'object',
          'additionalProperties': false,
          'required': [
            'feature_title',
            'summary',
            'assumptions',
            'questions',
            'tasks',
          ],
          'properties': {
            'feature_title': {'type': 'string'},
            'summary': {'type': 'string'},
            'assumptions': {
              'type': 'array',
              'items': {'type': 'string'}
            },
            'questions': {
              'type': 'array',
              'items': {'type': 'string'}
            },
            'tasks': {
              'type': 'array',
              'items': {
                'type': 'object',
                'additionalProperties': false,
                'required': [
                  'title',
                  'description',
                  'type',
                  'acceptance_criteria',
                  'dependencies',
                  'priority',
                ],
                'properties': {
                  'title': {'type': 'string'},
                  'description': {'type': 'string'},
                  'type': {
                    'type': 'string',
                    'enum': ['frontend', 'backend', 'api', 'design']
                  },
                  'acceptance_criteria': {
                    'type': 'array',
                    'items': {'type': 'string'}
                  },
                  'dependencies': {
                    'type': 'array',
                    'items': {'type': 'string'}
                  },
                  'priority': {'type': 'string', 'enum': ['P0', 'P1', 'P2']},
                },
              },
            },
          },
        },
      };

      final body = jsonEncode({
        'model': _model,
        'instructions': instructions.trim(),
        'input': 'Raw client brief:\n\n$briefText',
        if (previousResponseId != null) 'previous_response_id': previousResponseId,
        'text': {
          'format': {
            'type': 'json_schema',
            'name': 'developer_ticket_breakdown',
            'strict': true,
            // Responses API expects the actual JSON Schema here (not nested).
            'schema': schema['schema'],
          },
        },
      });

      final res = await _client.post(
        Uri.parse(_endpoint),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw StateError('OpenAI error ${res.statusCode}: ${res.body}');
      }

      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final responseId = decoded['id'];
      if (responseId is! String || responseId.isEmpty) {
        throw StateError('Unexpected OpenAI response: missing id.');
      }
      final outputText = _extractOutputText(decoded);

      final jsonObj = jsonDecode(outputText);
      if (jsonObj is! Map<String, dynamic>) {
        throw StateError('Model did not return a JSON object.');
      }
      return AiBreakdownResponse(responseId: responseId, json: jsonObj);
    } catch (ex) {
      Error.throwWithStackTrace(
        StateError('AI transform failed: $ex'),
        StackTrace.current,
      );
    }
  }

  String _extractOutputText(Map<String, dynamic> response) {
    final output = response['output'];
    if (output is! List) {
      throw StateError('Unexpected OpenAI response: missing output.');
    }

    for (final item in output) {
      if (item is Map<String, dynamic> && item['type'] == 'message') {
        final content = item['content'];
        if (content is List) {
          for (final c in content) {
            if (c is Map<String, dynamic> && c['type'] == 'output_text') {
              final text = c['text'];
              if (text is String && text.trim().isNotEmpty) {
                return text;
              }
            }
          }
        }
      }
    }

    throw StateError('No output_text found in OpenAI response.');
  }
}

