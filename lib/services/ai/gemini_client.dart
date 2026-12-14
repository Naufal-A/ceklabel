import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/ai_config.dart';
import '../../core/config/env_config.dart';
import 'groq_client.dart';

/// Client Google AI Studio (Gemini) untuk Vision AI utama/darurat
/// dan Text AI cadangan.
class GeminiClient {
  GeminiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<String> generateTextJson({
    required String systemPrompt,
    required String userPrompt,
    String model = AiConfig.geminiTextFallbackModel,
    bool jsonMode = true,
  }) async {
    final apiKey = EnvConfig.geminiApiKey;
    if (apiKey.isEmpty) {
      throw AiProviderException(
        'Gemini',
        'GEMINI_API_KEY belum dikonfigurasi.',
      );
    }

    final body = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userPrompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.1,
        if (jsonMode) 'responseMimeType': 'application/json',
      },
    };

    return _postGenerate(model: model, apiKey: apiKey, body: body);
  }

  Future<String> generateVisionJson({
    required String systemPrompt,
    required String userPrompt,
    required File imageFile,
    String model = AiConfig.geminiVisionPrimaryModel,
  }) async {
    final apiKey = EnvConfig.geminiApiKey;
    if (apiKey.isEmpty) {
      throw AiProviderException(
        'Gemini',
        'GEMINI_API_KEY belum dikonfigurasi.',
      );
    }

    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final body = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userPrompt},
            {
              'inlineData': {'mimeType': 'image/jpeg', 'data': base64Image},
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.1,
        'responseMimeType': 'application/json',
      },
    };

    return _postGenerate(model: model, apiKey: apiKey, body: body);
  }

  Future<String> _postGenerate({
    required String model,
    required String apiKey,
    required Map<String, dynamic> body,
  }) async {
    final response = await _http
        .post(
          AiConfig.geminiGenerateUri(model, apiKey),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(AiConfig.requestTimeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiProviderException(
        'Gemini ($model)',
        response.body,
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw AiProviderException('Gemini ($model)', 'Kandidat respons kosong.');
    }

    final parts = candidates.first['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw AiProviderException('Gemini ($model)', 'Parts respons kosong.');
    }

    final text = parts.first['text']?.toString();
    if (text == null || text.trim().isEmpty) {
      throw AiProviderException('Gemini ($model)', 'Teks respons kosong.');
    }
    return text;
  }
}
