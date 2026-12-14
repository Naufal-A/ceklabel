import 'dart:io';

import '../../core/config/ai_config.dart';
import '../../core/utils/json_parser.dart';
import '../../models/analysis_result.dart';
import '../../models/scan_mode.dart';
import '../../models/user_profile.dart';
import 'ai_prompt_builder.dart';
import 'gemini_client.dart';
import 'groq_client.dart';

/// Mengatur eksekusi Jalur 1 (OCR -> Text AI) dan Jalur 2 (Vision AI)
/// beserta mekanisme fallback otomatis antar provider gratis.
class AiRouterService {
  AiRouterService({
    GroqClient? groqClient,
    GeminiClient? geminiClient,
  })  : _groq = groqClient ?? GroqClient(),
        _gemini = geminiClient ?? GeminiClient();

  final GroqClient _groq;
  final GeminiClient _gemini;

  /// Jalur 1: Text AI (Utama: Groq, Cadangan: Gemini).
  Future<AnalysisResult> analyzeText({
    required ScanMode mode,
    required UserProfile profile,
    required String ocrText,
    List<String> localBlacklistMatches = const [],
  }) async {
    final systemPrompt = AiPromptBuilder.buildSystemPrompt(mode);
    final userPrompt = AiPromptBuilder.buildTextAnalysisPrompt(
      mode: mode,
      profile: profile,
      ocrText: ocrText,
      localBlacklistMatches: localBlacklistMatches,
    );

    final errors = <String>[];

    // Utama: Groq openai/gpt-oss-120b
    try {
      final raw = await _groq.generateTextJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        model: AiConfig.groqTextPrimaryModel,
      );
      return _parseResult(
        raw: raw,
        mode: mode,
        source: AnalysisSource.textAi,
        providerLabel: 'Groq (${AiConfig.groqTextPrimaryModel})',
        extractedText: ocrText,
        localBlacklistMatches: localBlacklistMatches,
      );
    } catch (e) {
      errors.add('Groq Text: $e');
    }

    // Cadangan: Gemini gemini-3.5-flash-lite
    try {
      final raw = await _gemini.generateTextJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        model: AiConfig.geminiTextFallbackModel,
      );
      return _parseResult(
        raw: raw,
        mode: mode,
        source: AnalysisSource.textAi,
        providerLabel: 'Gemini (${AiConfig.geminiTextFallbackModel})',
        extractedText: ocrText,
        localBlacklistMatches: localBlacklistMatches,
      );
    } catch (e) {
      errors.add('Gemini Text Fallback: $e');
    }

    throw Exception(
      'Semua provider Jalur 1 (Text AI) gagal: ${errors.join(' | ')}',
    );
  }

  /// Jalur 2: Vision AI (Utama: Gemini Flash-Lite, Cadangan: Groq Qwen, Darurat: Gemini Flash).
  Future<AnalysisResult> analyzeVision({
    required ScanMode mode,
    required UserProfile profile,
    required File imageFile,
    bool isNutritionTable = false,
  }) async {
    final systemPrompt = AiPromptBuilder.buildSystemPrompt(mode);
    final userPrompt = AiPromptBuilder.buildVisionAnalysisPrompt(
      mode: mode,
      profile: profile,
      isNutritionTable: isNutritionTable,
    );

    final errors = <String>[];

    // Utama: Gemini gemini-3.5-flash-lite
    try {
      final raw = await _gemini.generateVisionJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        imageFile: imageFile,
        model: AiConfig.geminiVisionPrimaryModel,
      );
      return _parseResult(
        raw: raw,
        mode: mode,
        source: AnalysisSource.visionAi,
        providerLabel: 'Gemini Vision (${AiConfig.geminiVisionPrimaryModel})',
      );
    } catch (e) {
      errors.add('Gemini Vision Primary: $e');
    }

    // Cadangan: Groq qwen/qwen3.8-27b
    try {
      final raw = await _groq.generateVisionJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        imageFile: imageFile,
        model: AiConfig.groqVisionFallbackModel,
      );
      return _parseResult(
        raw: raw,
        mode: mode,
        source: AnalysisSource.visionAi,
        providerLabel: 'Groq Vision (${AiConfig.groqVisionFallbackModel})',
      );
    } catch (e) {
      errors.add('Groq Vision Fallback: $e');
    }

    // Darurat: Gemini gemini-3.8-flash
    try {
      final raw = await _gemini.generateVisionJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        imageFile: imageFile,
        model: AiConfig.geminiVisionEmergencyModel,
      );
      return _parseResult(
        raw: raw,
        mode: mode,
        source: AnalysisSource.visionAi,
        providerLabel:
            'Gemini Emergency (${AiConfig.geminiVisionEmergencyModel})',
      );
    } catch (e) {
      errors.add('Gemini Vision Emergency: $e');
    }

    throw Exception(
      'Semua provider Jalur 2 (Vision AI) gagal: ${errors.join(' | ')}',
    );
  }

  /// Pertanyaan lanjutan cepat (Quick Follow-up) berbasis hasil analisis sebelumnya.
  Future<String> askFollowUp({
    required ScanMode mode,
    required UserProfile profile,
    required AnalysisResult previousResult,
    required String question,
  }) async {
    const systemPrompt =
        'Anda adalah asisten CekLabel yang menjawab pertanyaan lanjutan secara singkat, jelas, dan berbasis pencocokan komposisi.';
    final userPrompt = AiPromptBuilder.buildFollowUpPrompt(
      mode: mode,
      profile: profile,
      previousResult: previousResult,
      question: question,
    );

    try {
      return await _groq.generateTextJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        model: AiConfig.groqTextPrimaryModel,
        jsonMode: false,
      );
    } catch (_) {
      return await _gemini.generateTextJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        model: AiConfig.geminiTextFallbackModel,
        jsonMode: false,
      );
    }
  }

  /// Pertanyaan tanpa foto label (pengguna mengetik nama produk sendiri).
  Future<String> askAboutProduct({
    required ScanMode mode,
    required UserProfile profile,
    required String question,
  }) async {
    const systemPrompt =
        'Anda adalah asisten CekLabel yang menjawab pertanyaan soal produk dan komposisinya secara singkat, jelas, dan aman.';
    final userPrompt = AiPromptBuilder.buildManualAskPrompt(
      mode: mode,
      profile: profile,
      question: question,
    );

    try {
      return await _groq.generateTextJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        model: AiConfig.groqTextPrimaryModel,
        jsonMode: false,
      );
    } catch (_) {
      return await _gemini.generateTextJson(
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        model: AiConfig.geminiTextFallbackModel,
        jsonMode: false,
      );
    }
  }

  AnalysisResult _parseResult({
    required String raw,
    required ScanMode mode,
    required AnalysisSource source,
    required String providerLabel,
    String? extractedText,
    List<String> localBlacklistMatches = const [],
  }) {
    final map = JsonParser.decodeAiJson(raw);
    return AnalysisResult.fromJson(
      map,
      mode: mode,
      source: source,
      providerLabel: providerLabel,
      extractedText: extractedText,
      localBlacklistMatches: localBlacklistMatches,
    );
  }
}
