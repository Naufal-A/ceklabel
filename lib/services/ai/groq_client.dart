import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/ai_config.dart';
import '../../core/config/env_config.dart';

class AiProviderException implements Exception {
  AiProviderException(this.provider, this.message, {this.statusCode});

  final String provider;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'AiProviderException($provider, $statusCode): $message';
}

/// Client Groq API untuk Text AI utama (`openai/gpt-oss-120b`)
/// dan Vision AI cadangan (`qwen/qwen3.8-27b`).
class GroqClient {
  GroqClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<String> generateTextJson({
    required String systemPrompt,
    required String userPrompt,
    String model = AiConfig.groqTextPrimaryModel,
    bool jsonMode = true,
  }) async {
    final apiKey = EnvConfig.groqApiKey;
    if (apiKey.isEmpty) {
      throw AiProviderException('Groq', 'GROQ_API_KEY belum dikonfigurasi.');
    }

    final body = <String, dynamic>{
      'model': model,
      'temperature': 0.1,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ],
      if (jsonMode) 'response_format': {'type': 'json_object'},
    };

    return _postChat(apiKey: apiKey, body: body);
  }

  Future<String> generateVisionJson({
    required String systemPrompt,
    required String userPrompt,
    required File imageFile,
    String model = AiConfig.groqVisionFallbackModel,
  }) async {
    final apiKey = EnvConfig.groqApiKey;
    if (apiKey.isEmpty) {
      throw AiProviderException('Groq', 'GROQ_API_KEY belum dikonfigurasi.');
    }

    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final body = <String, dynamic>{
      'model': model,
      'temperature': 0.1,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': userPrompt},
            {
              'type': 'image_url',
              'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
            },
          ],
        },
      ],
      'response_format': {'type': 'json_object'},
    };

    return _postChat(apiKey: apiKey, body: body);
  }

  Future<String> _postChat({
    required String apiKey,
    required Map<String, dynamic> body,
  }) async {
    final response = await _http
        .post(
          Uri.parse(AiConfig.groqChatEndpoint),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(AiConfig.requestTimeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiProviderException(
        'Groq',
        response.body,
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = decoded['choices'] as List?;
    if (choices == null || choices.isEmpty) {
      throw AiProviderException('Groq', 'Respons Groq kosong.');
    }

    final content = choices.first['message']?['content']?.toString();
    if (content == null || content.trim().isEmpty) {
      throw AiProviderException('Groq', 'Konten pesan Groq kosong.');
    }
    return content;
  }
}
